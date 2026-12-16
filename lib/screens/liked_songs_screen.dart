import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class LikedSongsScreen extends StatefulWidget {
  const LikedSongsScreen({super.key});

  @override
  State<LikedSongsScreen> createState() => _LikedSongsScreenState();
}

class _LikedSongsScreenState extends State<LikedSongsScreen> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<LibraryProvider>(
        builder: (context, lib, _) {
          final allLiked = lib.likedTracks;
          final tracks = _filter.isEmpty
              ? allLiked
              : allLiked
                  .where((t) =>
                      t.title.toLowerCase().contains(_filter.toLowerCase()) ||
                      t.artistName
                          .toLowerCase()
                          .contains(_filter.toLowerCase()))
                  .toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 210,
                pinned: true,
                backgroundColor: const Color(0xFF281B4D),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Liked Songs',
                    style: AppTypography.playerSongTitle,
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF5B2E91), Color(0xFF1A2A52)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 72,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _filter = v),
                          decoration: InputDecoration(
                            hintText: 'Filter liked songs...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            filled: true,
                            fillColor: AppColors.surfaceElevated,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SpringButton(
                        onTap: tracks.isEmpty
                            ? null
                            : () =>
                                context.read<PlayerProvider>().playQueue(tracks),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.black,
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (tracks.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No liked songs yet. Tap the heart on any track!',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => TrackTile(
                      track: tracks[index],
                      index: index,
                      onTap: () => context.read<PlayerProvider>().playQueue(
                            tracks,
                            startIndex: index,
                          ),
                    ),
                    childCount: tracks.length,
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 60)),
            ],
          );
        },
      ),
    );
  }
}
