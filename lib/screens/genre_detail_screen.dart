import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class GenreDetailScreen extends StatelessWidget {
  const GenreDetailScreen({super.key, required this.genre});

  final GenreCategory genre;

  @override
  Widget build(BuildContext context) {
    final tracks = LibraryData.tracks
        .where((t) => t.genre.toLowerCase() == genre.name.toLowerCase())
        .toList();
    final displayTracks =
        tracks.isEmpty ? LibraryData.tracks.take(4).toList() : tracks;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: genre.gradient.last,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(genre.name, style: AppTypography.playerSongTitle),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: genre.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Opacity(
                      opacity: 0.25,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          genre.coverAsset,
                          width: 140,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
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
                    child: Text(
                      genre.description,
                      style: AppTypography.artistName.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SpringButton(
                    onTap: () =>
                        context.read<PlayerProvider>().playQueue(displayTracks),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Play Mix',
                            style: AppTypography.navigation.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => TrackTile(
                track: displayTracks[index],
                index: index,
                onTap: () => context.read<PlayerProvider>().playQueue(
                      displayTracks,
                      startIndex: index,
                    ),
              ),
              childCount: displayTracks.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 60)),
        ],
      ),
    );
  }
}
