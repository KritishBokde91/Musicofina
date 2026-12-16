import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/utils/color_extractor.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';

/// Central playback, queue, equalizer, sleep-timer, and dynamic-palette controller.
class PlayerProvider extends ChangeNotifier {
  PlayerProvider() {
    _queue = List<Track>.from(LibraryData.tracks.take(6));
    _currentIndex = 0;
    _initAudio();
    _extractCurrentPalette();
  }

  final AudioPlayer _player = AudioPlayer();
  final Random _random = Random();
  bool _disposed = false;
  bool _hasLoadedSource = false;
  bool _isLoadingTrack = false;
  bool _isSeeking = false;
  bool _isHandlingCompletion = false;

  late List<Track> _queue;
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isShuffle = false;
  PlayerRepeatMode _repeatMode = PlayerRepeatMode.off;

  Duration _position = Duration.zero;
  Duration _duration = LibraryData.tracks.first.duration;
  ExtractedPalette _palette = ColorExtractor.fallback;

  // Equalizer state (5 bands: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz) in [-12, +12] dB
  List<double> _eqBands = [1.5, 0.5, 0.0, 2.0, 3.0];
  String _eqPreset = 'Balanced';

  // Sleep timer state
  Timer? _sleepTimer;
  Duration? _sleepRemaining;
  bool _sleepEndOfTrack = false;

  // Listening insights
  int _tracksPlayed = 14;
  int _listeningSeconds = 2480;
  final List<String> _recentTrackIds = ['t1', 't6', 't11', 't3', 't4'];
  final Map<String, int> _genrePlayCounts = {
    'Ambient': 8,
    'Electronic': 6,
    'Lo-Fi': 4,
    'Focus': 5,
    'Acoustic': 3,
    'Chill': 4,
  };

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  int _lastSecondRecorded = -1;

  List<Track> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  Track get currentTrack =>
      _queue.isNotEmpty ? _queue[_currentIndex] : LibraryData.tracks.first;
  bool get isPlaying => _isPlaying;
  bool get isShuffle => _isShuffle;
  PlayerRepeatMode get repeatMode => _repeatMode;
  Duration get position => _position;
  Duration get duration =>
      _duration.inMilliseconds > 0 ? _duration : currentTrack.duration;
  ExtractedPalette get palette => _palette;

  List<double> get eqBands => List.unmodifiable(_eqBands);
  String get eqPreset => _eqPreset;

  Duration? get sleepRemaining => _sleepRemaining;
  bool get sleepEndOfTrack => _sleepEndOfTrack;
  bool get hasSleepTimer => _sleepRemaining != null || _sleepEndOfTrack;

  int get tracksPlayed => _tracksPlayed;
  int get listeningSeconds => _listeningSeconds;
  List<Track> get recentTracks =>
      _recentTrackIds.map(LibraryData.trackById).toList();
  Map<String, int> get genrePlayCounts => Map.unmodifiable(_genrePlayCounts);

  void _initAudio() {
    _attachListeners();
    _configureAudioSession();
  }

  void _attachListeners() {
    _posSub = _player.onPositionChanged.listen((pos) {
      if (_disposed || _isSeeking || _isLoadingTrack) return;
      _position = pos;
      if (pos.inSeconds != _lastSecondRecorded && _isPlaying) {
        _lastSecondRecorded = pos.inSeconds;
        _listeningSeconds++;
      }
      notifyListeners();
    });

    _durSub = _player.onDurationChanged.listen((dur) {
      if (_disposed) return;
      if (dur.inMilliseconds > 0) {
        _duration = dur;
        notifyListeners();
      }
    });

    _stateSub = _player.onPlayerStateChanged.listen((state) {
      if (_disposed) return;
      if (state == PlayerState.completed) {
        _handleTrackCompleted();
        return;
      }
      if (_isLoadingTrack) return;
      final playing = state == PlayerState.playing;
      if (playing != _isPlaying) {
        _isPlaying = playing;
        notifyListeners();
      }
    });

    _completeSub = _player.onPlayerComplete.listen((_) {
      if (_disposed) return;
      _handleTrackCompleted();
    });
  }

  Future<void> _configureAudioSession() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.defaultToSpeaker},
          ),
        ),
      );
    } catch (_) {
      // Safe fallback in headless test environments without platform audio plugins.
    }
  }

  Future<void> _loadAndPlayCurrent() async {
    final track = currentTrack;
    _isLoadingTrack = true;
    _isHandlingCompletion = false;
    _position = Duration.zero;
    _duration = track.duration;
    _lastSecondRecorded = -1;
    _isPlaying = true;
    _recordTrackPlay(track);
    unawaited(_extractCurrentPalette());
    notifyListeners();

    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource(track.audioAsset));
      _hasLoadedSource = true;
    } catch (_) {
      // Keep UI responsive in headless environments.
    } finally {
      _isLoadingTrack = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  void _recordTrackPlay(Track track) {
    _tracksPlayed++;
    _recentTrackIds.remove(track.id);
    _recentTrackIds.insert(0, track.id);
    if (_recentTrackIds.length > 12) {
      _recentTrackIds.removeLast();
    }
    _genrePlayCounts[track.genre] = (_genrePlayCounts[track.genre] ?? 0) + 1;
  }

  Future<void> _extractCurrentPalette() async {
    final extracted = await ColorExtractor.fromAsset(currentTrack.coverAsset);
    if (_disposed) return;
    _palette = extracted;
    notifyListeners();
  }

  Future<void> playTrack(Track track, {List<Track>? contextQueue}) async {
    if (contextQueue != null && contextQueue.isNotEmpty) {
      _queue = List<Track>.from(contextQueue);
      final idx = _queue.indexWhere((t) => t.id == track.id);
      _currentIndex = idx >= 0 ? idx : 0;
    } else {
      final existingIdx = _queue.indexWhere((t) => t.id == track.id);
      if (existingIdx >= 0) {
        _currentIndex = existingIdx;
      } else {
        _queue.insert(0, track);
        _currentIndex = 0;
      }
    }
    await _loadAndPlayCurrent();
  }

  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _queue = List<Track>.from(tracks);
    _currentIndex = startIndex.clamp(0, _queue.length - 1);
    await _loadAndPlayCurrent();
  }

  Future<void> togglePlayPause() async {
    try {
      if (_isPlaying) {
        await _player.pause();
        _isPlaying = false;
      } else {
        if (!_hasLoadedSource) {
          final resumePos = _position;
          await _player.setReleaseMode(ReleaseMode.stop);
          await _player.play(AssetSource(currentTrack.audioAsset));
          _hasLoadedSource = true;
          if (resumePos > Duration.zero) {
            await _player.seek(resumePos);
          }
        } else if (_position == Duration.zero) {
          await _player.play(AssetSource(currentTrack.audioAsset));
        } else {
          await _player.resume();
        }
        _isPlaying = true;
      }
    } catch (_) {
      _isPlaying = !_isPlaying;
    }
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> seek(Duration target) async {
    final maxMs = duration.inMilliseconds;
    final clamped = Duration(
      milliseconds: target.inMilliseconds.clamp(0, maxMs > 0 ? maxMs : 0),
    );
    _isSeeking = true;
    _position = clamped;
    notifyListeners();
    try {
      if (!_hasLoadedSource) {
        await _player.setReleaseMode(ReleaseMode.stop);
        await _player.setSource(AssetSource(currentTrack.audioAsset));
        _hasLoadedSource = true;
      }
      await _player.seek(clamped);
    } catch (_) {
      // Safe fallback in headless environments.
    } finally {
      _isSeeking = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> skipNext() async {
    if (_queue.isEmpty) return;
    if (_isShuffle && _queue.length > 1) {
      int next;
      do {
        next = _random.nextInt(_queue.length);
      } while (next == _currentIndex);
      _currentIndex = next;
    } else if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0;
    }
    await _loadAndPlayCurrent();
  }

  Future<void> skipPrevious() async {
    if (_queue.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _queue.length - 1;
    }
    await _loadAndPlayCurrent();
  }

  Future<void> _handleTrackCompleted() async {
    if (_isHandlingCompletion || _isLoadingTrack) return;
    _isHandlingCompletion = true;

    try {
      if (_sleepEndOfTrack) {
        _sleepEndOfTrack = false;
        _isPlaying = false;
        _position = Duration.zero;
        notifyListeners();
        return;
      }

      if (_repeatMode == PlayerRepeatMode.one) {
        await _loadAndPlayCurrent();
        return;
      }

      if (_currentIndex < _queue.length - 1 ||
          _repeatMode == PlayerRepeatMode.all ||
          _isShuffle) {
        await skipNext();
      } else {
        _isPlaying = false;
        _position = Duration.zero;
        _hasLoadedSource = false;
        notifyListeners();
      }
    } finally {
      _isHandlingCompletion = false;
    }
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = switch (_repeatMode) {
      PlayerRepeatMode.off => PlayerRepeatMode.all,
      PlayerRepeatMode.all => PlayerRepeatMode.one,
      PlayerRepeatMode.one => PlayerRepeatMode.off,
    };
    notifyListeners();
  }

  void addToQueue(Track track) {
    _queue.add(track);
    notifyListeners();
  }

  void removeFromQueue(int index) {
    if (index < 0 || index >= _queue.length || _queue.length <= 1) return;
    if (index == _currentIndex) return;
    _queue.removeAt(index);
    if (index < _currentIndex) {
      _currentIndex--;
    }
    notifyListeners();
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= _queue.length ||
        newIndex < 0 ||
        newIndex >= _queue.length) {
      return;
    }

    final item = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, item);

    if (_currentIndex == oldIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex--;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex++;
    }
    notifyListeners();
  }

  void clearUpcoming() {
    if (_queue.length <= 1) return;
    final active = currentTrack;
    _queue = [active];
    _currentIndex = 0;
    notifyListeners();
  }

  // Equalizer methods
  static const Map<String, List<double>> eqPresets = {
    'Flat': [0.0, 0.0, 0.0, 0.0, 0.0],
    'Balanced': [1.5, 0.5, 0.0, 2.0, 3.0],
    'Bass Boost': [7.5, 5.0, 1.0, 0.0, 1.5],
    'Vocal': [-2.0, 0.5, 5.5, 4.0, 1.0],
    'Electronic': [6.0, 2.5, -1.5, 4.0, 6.5],
    'Late Night': [3.0, 1.5, 2.0, -1.0, -2.5],
  };

  void setEqBand(int index, double value) {
    if (index < 0 || index >= _eqBands.length) return;
    _eqBands = List<double>.from(_eqBands)..[index] = value.clamp(-12.0, 12.0);
    _eqPreset = 'Custom';
    notifyListeners();
  }

  void applyEqPreset(String presetName) {
    final values = eqPresets[presetName];
    if (values == null) return;
    _eqBands = List<double>.from(values);
    _eqPreset = presetName;
    notifyListeners();
  }

  // Sleep Timer methods
  void startSleepTimer(Duration duration) {
    _sleepTimer?.cancel();
    _sleepEndOfTrack = false;
    _sleepRemaining = duration;
    notifyListeners();

    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepRemaining == null) {
        timer.cancel();
        return;
      }
      if (_sleepRemaining!.inSeconds <= 1) {
        timer.cancel();
        _sleepRemaining = null;
        if (_isPlaying) {
          togglePlayPause();
        } else {
          notifyListeners();
        }
      } else {
        _sleepRemaining = _sleepRemaining! - const Duration(seconds: 1);
        notifyListeners();
      }
    });
  }

  void setSleepEndOfTrack() {
    _sleepTimer?.cancel();
    _sleepRemaining = null;
    _sleepEndOfTrack = true;
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepRemaining = null;
    _sleepEndOfTrack = false;
    notifyListeners();
  }

  /// Exposes track completion for deterministic unit testing.
  @visibleForTesting
  Future<void> debugSimulateTrackComplete() => _handleTrackCompleted();

  @override
  void dispose() {
    _disposed = true;
    _sleepTimer?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }
}
