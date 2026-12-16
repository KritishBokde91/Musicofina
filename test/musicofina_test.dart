import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/main_shell.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const channels = [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
    ];
    for (final name in channels) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => null,
      );
    }
  });
  test('All 14 bundled tracks, cover assets, and logo assets exist on disk', () {
    expect(
      File('assets/images/logo/musicofina_logo.png').existsSync(),
      isTrue,
    );
    for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      expect(
        File('android/app/src/main/res/mipmap-$density/ic_launcher.png')
            .existsSync(),
        isTrue,
      );
    }
    expect(LibraryData.tracks.length, 14);
    for (final track in LibraryData.tracks) {
      expect(
        File('assets/${track.audioAsset}').existsSync(),
        isTrue,
        reason: 'Missing audio asset: assets/${track.audioAsset}',
      );
      expect(
        File(track.coverAsset).existsSync(),
        isTrue,
        reason: 'Missing cover asset: ${track.coverAsset}',
      );
    }
  });

  test('PlayerProvider queue, shuffle, repeat, and EQ work correctly', () {
    final player = PlayerProvider();
    addTearDown(player.dispose);

    expect(player.queue.isNotEmpty, isTrue);
    expect(player.repeatMode, PlayerRepeatMode.off);

    player.cycleRepeatMode();
    expect(player.repeatMode, PlayerRepeatMode.all);
    player.cycleRepeatMode();
    expect(player.repeatMode, PlayerRepeatMode.one);
    player.cycleRepeatMode();
    expect(player.repeatMode, PlayerRepeatMode.off);

    final initialShuffle = player.isShuffle;
    player.toggleShuffle();
    expect(player.isShuffle, !initialShuffle);

    final beforeLen = player.queue.length;
    player.addToQueue(LibraryData.tracks.last);
    expect(player.queue.length, beforeLen + 1);

    player.applyEqPreset('Bass Boost');
    expect(player.eqPreset, 'Bass Boost');
    expect(player.eqBands.first, 7.5);
  });

  test('Seek before play, autoplay next, repeat one, and repeat all work', () async {
    final player = PlayerProvider();
    addTearDown(player.dispose);

    // 1. Drag/seek before pressing play should not get stuck
    await player.seek(const Duration(seconds: 25));
    expect(player.position, const Duration(seconds: 25));
    await player.togglePlayPause();
    expect(player.isPlaying, isTrue);

    // 2. Autoplay to next track when RepeatMode.off and not on last track
    final startIdx = player.currentIndex;
    await player.debugSimulateTrackComplete();
    expect(player.currentIndex, startIdx + 1);
    expect(player.isPlaying, isTrue);

    // 3. Repeat One stays on same track
    player.cycleRepeatMode(); // all
    player.cycleRepeatMode(); // one
    expect(player.repeatMode, PlayerRepeatMode.one);
    final repeatOneIdx = player.currentIndex;
    await player.debugSimulateTrackComplete();
    expect(player.currentIndex, repeatOneIdx);
    expect(player.isPlaying, isTrue);

    // 4. Repeat All wraps from last track back to index 0
    player.cycleRepeatMode(); // off
    player.cycleRepeatMode(); // all
    expect(player.repeatMode, PlayerRepeatMode.all);
    await player.playQueue(player.queue, startIndex: player.queue.length - 1);
    await player.debugSimulateTrackComplete();
    expect(player.currentIndex, 0);
    expect(player.isPlaying, isTrue);
  });

  test('LibraryProvider likes, follows, and playlists update state', () async {
    final lib = LibraryProvider();
    final trackId = LibraryData.tracks[4].id;
    final wasLiked = lib.isLiked(trackId);
    await lib.toggleLike(trackId);
    expect(lib.isLiked(trackId), !wasLiked);

    final initialPlaylists = lib.playlists.length;
    lib.createPlaylist('Alpine Night', 'Focus mix');
    expect(lib.playlists.length, initialPlaylists + 1);
    expect(lib.playlists.first.title, 'Alpine Night');
  });

  testWidgets('MainShell adapts cleanly to mobile and desktop viewports', (
    tester,
  ) async {
    Widget buildTestApp() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LibraryProvider()),
          ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ],
        child: const MaterialApp(home: MainShell()),
      );
    }

    // Mobile viewport (390x844)
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Quick Picks'), findsOneWidget);

    // Desktop viewport (1100x800)
    tester.view.physicalSize = const Size(1100, 800);
    await tester.pumpWidget(buildTestApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Musicofina'), findsOneWidget);
  });
}
