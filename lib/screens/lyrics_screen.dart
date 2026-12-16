import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class LyricsScreen extends StatelessWidget {
  const LyricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        final track = player.currentTrack;
        final accent = player.palette.vibrant;
        final bg = player.palette.mutedDark;
        final lines = track.lyrics;

        int activeIdx = 0;
        for (int i = 0; i < lines.length; i++) {
          if (player.position >= lines[i].timestamp) {
            activeIdx = i;
          }
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bg, AppColors.background],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.songList.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${track.artistName} • Liner Notes & Sync',
                                style: AppTypography.playbackTimer.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SpringButton(
                          onTap: player.togglePlayPause,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              player.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      itemCount: lines.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 22),
                      itemBuilder: (context, index) {
                        final line = lines[index];
                        final active = index == activeIdx;
                        return GestureDetector(
                          onTap: () => player.seek(line.timestamp),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 280),
                            style: AppTypography.playerSongTitle.copyWith(
                              fontSize: active ? 24 : 19,
                              color: active
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.36),
                              height: 1.35,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatDuration(line.timestamp),
                                  style: AppTypography.playbackTimer.copyWith(
                                    color: active ? accent : Colors.white30,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(line.text),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
