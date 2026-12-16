import 'package:material_ui/material_ui.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages user library, liked tracks, followed artists, playlists, search history,
/// and persistent user preferences.
class LibraryProvider extends ChangeNotifier {
  LibraryProvider() {
    _playlists = List<Playlist>.from(LibraryData.playlists);
    _loadPrefs();
  }

  static const _keyOnboarding = 'onboarding_complete';
  static const _keyLiked = 'liked_track_ids';
  static const _keyFollowed = 'followed_artist_ids';
  static const _keyDynamicColors = 'pref_dynamic_colors';
  static const _keyCrossfade = 'pref_crossfade';
  static const _keyGapless = 'pref_gapless';
  static const _keyHighContrast = 'pref_high_contrast';
  static const _keyVisualizer = 'pref_visualizer_style';

  bool _onboardingComplete = false;
  final Set<String> _likedTrackIds = {'t1', 't2', 't6', 't11'};
  final Set<String> _followedArtistIds = {'dhalius', 'aydio'};
  late List<Playlist> _playlists;
  final List<String> _recentSearches = ['Misty', 'Aydio', 'Synthwave', 'Lotus'];

  // Settings
  bool _dynamicColors = true;
  bool _crossfade = true;
  bool _gaplessPlayback = true;
  bool _highContrast = false;
  VisualizerStyle _visualizerStyle = VisualizerStyle.bars;

  bool get onboardingComplete => _onboardingComplete;
  Set<String> get likedTrackIds => Set.unmodifiable(_likedTrackIds);
  List<Track> get likedTracks =>
      _likedTrackIds.map(LibraryData.trackById).toList();
  Set<String> get followedArtistIds => Set.unmodifiable(_followedArtistIds);
  List<Playlist> get playlists => List.unmodifiable(_playlists);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  bool get dynamicColors => _dynamicColors;
  bool get crossfade => _crossfade;
  bool get gaplessPlayback => _gaplessPlayback;
  bool get highContrast => _highContrast;
  VisualizerStyle get visualizerStyle => _visualizerStyle;

  bool isLiked(String trackId) => _likedTrackIds.contains(trackId);
  bool isFollowing(String artistId) => _followedArtistIds.contains(artistId);

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingComplete = prefs.getBool(_keyOnboarding) ?? false;
      final savedLikes = prefs.getStringList(_keyLiked);
      if (savedLikes != null) {
        _likedTrackIds
          ..clear()
          ..addAll(savedLikes);
      }
      final savedFollows = prefs.getStringList(_keyFollowed);
      if (savedFollows != null) {
        _followedArtistIds
          ..clear()
          ..addAll(savedFollows);
      }
      _dynamicColors = prefs.getBool(_keyDynamicColors) ?? true;
      _crossfade = prefs.getBool(_keyCrossfade) ?? true;
      _gaplessPlayback = prefs.getBool(_keyGapless) ?? true;
      _highContrast = prefs.getBool(_keyHighContrast) ?? false;
      final visIndex = prefs.getInt(_keyVisualizer) ?? 0;
      _visualizerStyle = VisualizerStyle
          .values[visIndex.clamp(0, VisualizerStyle.values.length - 1)];
      notifyListeners();
    } catch (_) {}
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnboarding, true);
    } catch (_) {}
  }

  Future<void> resetOnboarding() async {
    _onboardingComplete = false;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnboarding, false);
    } catch (_) {}
  }

  Future<void> toggleLike(String trackId) async {
    if (_likedTrackIds.contains(trackId)) {
      _likedTrackIds.remove(trackId);
    } else {
      _likedTrackIds.add(trackId);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyLiked, _likedTrackIds.toList());
    } catch (_) {}
  }

  Future<void> toggleFollowArtist(String artistId) async {
    if (_followedArtistIds.contains(artistId)) {
      _followedArtistIds.remove(artistId);
    } else {
      _followedArtistIds.add(artistId);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyFollowed, _followedArtistIds.toList());
    } catch (_) {}
  }

  void createPlaylist(String title, String subtitle) {
    final id = 'pl_user_${DateTime.now().millisecondsSinceEpoch}';
    _playlists.insert(
      0,
      Playlist(
        id: id,
        title: title.trim().isEmpty ? 'Untitled Mix' : title.trim(),
        subtitle: subtitle.trim().isEmpty
            ? 'Custom playlist'
            : subtitle.trim(),
        coverAsset: 'assets/images/albums/album_horizon.jpg',
        trackIds: ['t1', 't3'],
        isUserCreated: true,
      ),
    );
    notifyListeners();
  }

  void addTrackToPlaylist(String playlistId, String trackId) {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final pl = _playlists[idx];
    if (pl.trackIds.contains(trackId)) return;
    _playlists[idx] = pl.copyWith(trackIds: [...pl.trackIds, trackId]);
    notifyListeners();
  }

  void removeTrackFromPlaylist(String playlistId, String trackId) {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final pl = _playlists[idx];
    _playlists[idx] = pl.copyWith(
      trackIds: pl.trackIds.where((id) => id != trackId).toList(),
    );
    notifyListeners();
  }

  void addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.remove(trimmed);
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 8) {
      _recentSearches.removeLast();
    }
    notifyListeners();
  }

  void removeRecentSearch(String query) {
    _recentSearches.remove(query);
    notifyListeners();
  }

  Future<void> setDynamicColors(bool val) async {
    _dynamicColors = val;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDynamicColors, val);
    } catch (_) {}
  }

  Future<void> setCrossfade(bool val) async {
    _crossfade = val;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyCrossfade, val);
    } catch (_) {}
  }

  Future<void> setGaplessPlayback(bool val) async {
    _gaplessPlayback = val;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyGapless, val);
    } catch (_) {}
  }

  Future<void> setHighContrast(bool val) async {
    _highContrast = val;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyHighContrast, val);
    } catch (_) {}
  }

  Future<void> setVisualizerStyle(VisualizerStyle style) async {
    _visualizerStyle = style;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyVisualizer, style.index);
    } catch (_) {}
  }
}
