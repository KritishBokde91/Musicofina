import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/now_playing_screen.dart';
import 'package:musicofina/widgets/audio_visualizer.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

/// Persistent frosted-glass mini-player with Hero album art transition,
/// swipe-to-skip gesture, and live equalizer indicator.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, this.isDesktopBar = false});

  final bool isDesktopBar;

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        final track = player.currentTrack;
        final dynamicColors = context.select<LibraryProvider, bool>(
          (l) => l.dynamicColors,
        );
        final accent =
            dynamicColors ? player.palette.vibrant : AppColors.primary;
        final bgTint =
            dynamicColors ? player.palette.mutedDark : AppColors.surfaceElevated;
        final progress = player.duration.inMilliseconds > 0
            ? (player.position.inMilliseconds / player.duration.inMilliseconds)
                .clamp(0.0, 1.0)
            : 0.0;

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder<void>(
                transitionDuration: const Duration(milliseconds: 420),
                reverseTransitionDuration: const Duration(milliseconds: 340),
                pageBuilder: (_, animation, _) => FadeTransition(
                  opacity: animation,
                  child: const NowPlayingScreen(),
                ),
              ),
            );
          },
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -300) {
              player.skipNext();
            } else if (v > 300) {
              player.skipPrevious();
            }
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(isDesktopBar ? 16 : 22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      bgTint.withValues(alpha: 0.90),
                      AppColors.surfaceElevated.withValues(alpha: 0.86),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(isDesktopBar ? 16 : 22),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.35),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'album-art-${track.id}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                track.coverAsset,
                                width: 46,
                                height: 46,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        track.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.songList.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (player.isPlaying)
                                      MiniEqualizerBars(
                                        isPlaying: true,
                                        color: accent,
                                        size: 13,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  track.artistName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.navigation.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Consumer<LibraryProvider>(
                            builder: (context, lib, _) {
                              return AnimatedHeartButton(
                                isLiked: lib.isLiked(track.id),
                                size: 20,
                                onTap: () => lib.toggleLike(track.id),
                              );
                            },
                          ),
                          const SizedBox(width: 4),
                          SpringButton(
                            onTap: player.togglePlayPause,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                player.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.black,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Hairline progress bar
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 2.5,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
