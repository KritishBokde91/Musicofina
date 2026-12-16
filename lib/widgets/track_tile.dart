import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/audio_visualizer.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

/// Reusable track row with active equalizer indicator, like micro-interaction,
/// and bottom-sheet track actions (Add to Queue, Add to Playlist).
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.index,
    this.trailingExtra,
  });

  final Track track;
  final VoidCallback onTap;
  final int? index;
  final Widget? trailingExtra;

  @override
  Widget build(BuildContext context) {
    final isActive = context.select<PlayerProvider, bool>(
      (p) => p.currentTrack.id == track.id,
    );
    final isPlaying = context.select<PlayerProvider, bool>(
      (p) => p.isPlaying && p.currentTrack.id == track.id,
    );
    final accent = context.select<PlayerProvider, Color>(
      (p) => p.palette.vibrant,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            if (index != null) ...[
              SizedBox(
                width: 24,
                child: isActive
                    ? Center(
                        child: MiniEqualizerBars(
                          isPlaying: isPlaying,
                          color: accent,
                          size: 14,
                        ),
                      )
                    : Text(
                        '${index! + 1}',
                        textAlign: TextAlign.center,
                        style: AppTypography.playbackTimer.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
            ],
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                track.coverAsset,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.songList.copyWith(
                      color: isActive ? accent : AppColors.textPrimary,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${track.artistName} • ${formatDuration(track.duration)}',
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
              builder: (context, lib, _) => AnimatedHeartButton(
                isLiked: lib.isLiked(track.id),
                size: 20,
                onTap: () => lib.toggleLike(track.id),
              ),
            ),
            ?trailingExtra,
            IconButton(
              icon: const Icon(
                Icons.more_horiz_rounded,
                color: AppColors.textSecondary,
              ),
              onPressed: () => _showTrackMenu(context, track),
            ),
          ],
        ),
      ),
    );
  }

  void _showTrackMenu(BuildContext context, Track track) {
    final player = context.read<PlayerProvider>();
    final lib = context.read<LibraryProvider>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        track.coverAsset,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(track.title, style: AppTypography.songList),
                          Text(
                            '${track.artistName} • ${track.license}',
                            style: AppTypography.playbackTimer.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                ListTile(
                  leading: const Icon(Icons.queue_music_rounded),
                  title: const Text('Add to Up Next Queue'),
                  onTap: () {
                    player.addToQueue(track);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${track.title}" to queue'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_add_rounded),
                  title: const Text('Add to Playlist'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showPlaylistPicker(context, lib, track);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPlaylistPicker(
    BuildContext context,
    LibraryProvider lib,
    Track track,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Add to Playlist', style: AppTypography.playerSongTitle),
            const SizedBox(height: 12),
            ...lib.playlists.map(
              (pl) => ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    pl.coverAsset,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(pl.title),
                subtitle: Text('${pl.trackIds.length} tracks'),
                onTap: () {
                  lib.addTrackToPlaylist(pl.id, track.id);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added to "${pl.title}"'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
