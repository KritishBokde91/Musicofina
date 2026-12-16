import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/audio_visualizer.dart';
import 'package:provider/provider.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Up Next Queue'),
        actions: [
          TextButton(
            onPressed: () => context.read<PlayerProvider>().clearUpcoming(),
            child: const Text('Clear'),
          ),
        ],
      ),
      body: Consumer<PlayerProvider>(
        builder: (context, player, _) {
          final queue = player.queue;
          final accent = player.palette.vibrant;

          return ReorderableListView.builder(
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: queue.length,
            onReorderItem: player.reorderQueue,
            itemBuilder: (context, index) {
              final track = queue[index];
              final isCurrent = index == player.currentIndex;

              return Dismissible(
                key: ValueKey('${track.id}-$index'),
                direction: isCurrent
                    ? DismissDirection.none
                    : DismissDirection.endToStart,
                background: Container(
                  color: AppColors.coral.withValues(alpha: 0.25),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.coral,
                  ),
                ),
                onDismissed: (_) => player.removeFromQueue(index),
                child: ListTile(
                  onTap: () => player.playQueue(queue, startIndex: index),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      track.coverAsset,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    track.title,
                    style: AppTypography.songList.copyWith(
                      color: isCurrent ? accent : AppColors.textPrimary,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    '${track.artistName} • ${formatDuration(track.duration)}',
                    style: AppTypography.playbackTimer.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: isCurrent
                      ? MiniEqualizerBars(
                          isPlaying: player.isPlaying,
                          color: accent,
                          size: 16,
                        )
                      : ReorderableDragStartListener(
                          index: index,
                          child: const Icon(
                            Icons.drag_handle_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
