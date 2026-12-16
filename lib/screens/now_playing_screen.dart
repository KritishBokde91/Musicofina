import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/screens/equalizer_screen.dart';
import 'package:musicofina/screens/lyrics_screen.dart';
import 'package:musicofina/screens/queue_screen.dart';
import 'package:musicofina/screens/sleep_timer_screen.dart';
import 'package:musicofina/widgets/audio_visualizer.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  double? _dragValueMs;

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlayerProvider, LibraryProvider>(
      builder: (context, player, lib, _) {
        final track = player.currentTrack;
        final accent =
            lib.dynamicColors ? player.palette.vibrant : AppColors.primary;
        final bgDark =
            lib.dynamicColors ? player.palette.mutedDark : AppColors.surface;

        final maxMs = player.duration.inMilliseconds.toDouble().clamp(1.0, 1e9);
        final currentMs = (_dragValueMs ??
                player.position.inMilliseconds.toDouble())
            .clamp(0.0, maxMs);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  bgDark.withValues(alpha: 0.98),
                  AppColors.background,
                ],
                stops: const [0.0, 0.85],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > AppBreakpoints.tablet;
                  return Column(
                    children: [
                      _buildTopBar(context, track, accent),
                      Expanded(
                        child: isWide
                            ? Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(28),
                                      child: _buildArtworkAndVisualizer(
                                        track,
                                        player,
                                        lib,
                                        accent,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                      ),
                                      child: Center(
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 460,
                                          ),
                                          child: _buildControlsColumn(
                                            context,
                                            track,
                                            player,
                                            lib,
                                            accent,
                                            currentMs,
                                            maxMs,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: _buildArtworkAndVisualizer(
                                        track,
                                        player,
                                        lib,
                                        accent,
                                      ),
                                    ),
                                    _buildControlsColumn(
                                      context,
                                      track,
                                      player,
                                      lib,
                                      accent,
                                      currentMs,
                                      maxMs,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, Track track, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SpringButton(
            onTap: () => Navigator.of(context).pop(),
            child: const GlassPill(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.keyboard_arrow_down_rounded, size: 22),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              Text(
                'PLAYING FROM',
                style: AppTypography.playbackTimer.copyWith(
                  letterSpacing: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                track.albumTitle,
                style: AppTypography.navigation.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          SpringButton(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const QueueScreen()),
            ),
            child: const GlassPill(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.queue_music_rounded, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkAndVisualizer(
    Track track,
    PlayerProvider player,
    LibraryProvider lib,
    Color accent,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340, maxHeight: 340),
            child: AspectRatio(
              aspectRatio: 1,
              child: Hero(
                tag: 'album-art-${track.id}',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 450),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(
                          alpha: player.isPlaying ? 0.38 : 0.16,
                        ),
                        blurRadius: player.isPlaying ? 44 : 24,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(track.coverAsset, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: () {
            final nextIdx =
                (lib.visualizerStyle.index + 1) % VisualizerStyle.values.length;
            lib.setVisualizerStyle(VisualizerStyle.values[nextIdx]);
          },
          child: AudioVisualizer(
            isPlaying: player.isPlaying,
            accentColor: accent,
            bpm: track.bpm,
            style: lib.visualizerStyle,
            height: 58,
          ),
        ),
      ],
    );
  }

  Widget _buildControlsColumn(
    BuildContext context,
    Track track,
    PlayerProvider player,
    LibraryProvider lib,
    Color accent,
    double currentMs,
    double maxMs,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.playerSongTitle,
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ArtistProfileScreen(artistId: track.artistId),
                      ),
                    ),
                    child: Text(
                      track.artistName,
                      style: AppTypography.artistName.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedHeartButton(
              isLiked: lib.isLiked(track.id),
              size: 26,
              onTap: () => lib.toggleLike(track.id),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SliderTheme(
          data: Theme.of(context).sliderTheme.copyWith(
                activeTrackColor: accent,
                overlayColor: accent.withValues(alpha: 0.2),
              ),
          child: Slider(
            value: currentMs,
            min: 0,
            max: maxMs,
            onChanged: (v) => setState(() => _dragValueMs = v),
            onChangeEnd: (v) async {
              await player.seek(Duration(milliseconds: v.round()));
              if (mounted) {
                setState(() => _dragValueMs = null);
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(Duration(milliseconds: currentMs.round())),
                style: AppTypography.playbackTimer.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                formatDuration(player.duration),
                style: AppTypography.playbackTimer.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: player.toggleShuffle,
              icon: Icon(
                Icons.shuffle_rounded,
                color: player.isShuffle ? accent : Colors.white60,
              ),
            ),
            SpringButton(
              onTap: player.skipPrevious,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.skip_previous_rounded, size: 36),
              ),
            ),
            SpringButton(
              onTap: player.togglePlayPause,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.45),
                      blurRadius: 24,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  player.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.black,
                  size: 38,
                ),
              ),
            ),
            SpringButton(
              onTap: player.skipNext,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.skip_next_rounded, size: 36),
              ),
            ),
            IconButton(
              onPressed: player.cycleRepeatMode,
              icon: Icon(
                player.repeatMode == PlayerRepeatMode.one
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded,
                color: player.repeatMode == PlayerRepeatMode.off
                    ? Colors.white60
                    : accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ToolPill(
              icon: Icons.lyrics_outlined,
              label: 'Lyrics',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LyricsScreen()),
              ),
            ),
            _ToolPill(
              icon: Icons.equalizer_rounded,
              label: 'EQ',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EqualizerScreen(),
                ),
              ),
            ),
            _ToolPill(
              icon: Icons.bedtime_outlined,
              label: player.hasSleepTimer ? 'Active' : 'Sleep',
              highlight: player.hasSleepTimer ? accent : null,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SleepTimerScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolPill extends StatelessWidget {
  const _ToolPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    return SpringButton(
      onTap: onTap,
      child: GlassPill(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        borderColor: highlight ?? AppColors.borderSubtle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: highlight ?? Colors.white70),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.playbackTimer.copyWith(
                color: highlight ?? Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
