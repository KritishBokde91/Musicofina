import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class SleepTimerScreen extends StatelessWidget {
  const SleepTimerScreen({super.key});

  static const _durations = [
    (label: '5 min', duration: Duration(minutes: 5)),
    (label: '15 min', duration: Duration(minutes: 15)),
    (label: '30 min', duration: Duration(minutes: 30)),
    (label: '45 min', duration: Duration(minutes: 45)),
    (label: '60 min', duration: Duration(minutes: 60)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sleep Timer')),
      body: Consumer<PlayerProvider>(
        builder: (context, player, _) {
          final accent = player.palette.vibrant;
          final remaining = player.sleepRemaining;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface,
                        border: Border.all(
                          color: player.hasSleepTimer
                              ? accent
                              : AppColors.borderSubtle,
                          width: 3,
                        ),
                        boxShadow: [
                          if (player.hasSleepTimer)
                            BoxShadow(
                              color: accent.withValues(alpha: 0.28),
                              blurRadius: 28,
                            ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bedtime_rounded,
                              size: 32,
                              color: player.hasSleepTimer
                                  ? accent
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              player.sleepEndOfTrack
                                  ? 'End of Track'
                                  : remaining != null
                                      ? formatDuration(remaining)
                                      : 'Off',
                              style: AppTypography.playerSongTitle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  ..._durations.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SpringButton(
                        pressedScale: 0.97,
                        onTap: () => player.startSleepTimer(item.duration),
                        child: GlassPill(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item.label, style: AppTypography.songList),
                              Icon(
                                Icons.timer_outlined,
                                color: accent,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SpringButton(
                      pressedScale: 0.97,
                      onTap: player.setSleepEndOfTrack,
                      child: GlassPill(
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        borderColor: player.sleepEndOfTrack
                            ? accent
                            : AppColors.borderSubtle,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stop at end of current track',
                              style: AppTypography.songList,
                            ),
                            Icon(
                              Icons.music_off_rounded,
                              color: accent,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (player.hasSleepTimer) ...[
                    const SizedBox(height: 10),
                    FilledButton.tonal(
                      onPressed: player.cancelSleepTimer,
                      child: const Text('Turn Off Sleep Timer'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
