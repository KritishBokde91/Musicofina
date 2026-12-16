import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/screens/genre_detail_screen.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim().toLowerCase();
    final matchedTracks = trimmed.isEmpty
        ? const <Track>[]
        : LibraryData.tracks
            .where((t) =>
                t.title.toLowerCase().contains(trimmed) ||
                t.artistName.toLowerCase().contains(trimmed) ||
                t.genre.toLowerCase().contains(trimmed) ||
                t.albumTitle.toLowerCase().contains(trimmed))
            .toList();
    final matchedArtists = trimmed.isEmpty
        ? const <Artist>[]
        : LibraryData.artists
            .where((a) =>
                a.name.toLowerCase().contains(trimmed) ||
                a.genre.toLowerCase().contains(trimmed))
            .toList();

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > AppBreakpoints.tablet;
          final gridCols = isWide ? 3 : 2;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Search', style: AppTypography.playlistHeading),
                      const SizedBox(height: 14),
                      GlassPill(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        borderRadius: 18,
                        child: TextField(
                          controller: _controller,
                          onChanged: (v) => setState(() => _query = v),
                          onSubmitted: (v) =>
                              context.read<LibraryProvider>().addRecentSearch(v),
                          style: AppTypography.songList,
                          decoration: InputDecoration(
                            icon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.textSecondary,
                            ),
                            hintText: 'Tracks, artists, moods, albums...',
                            hintStyle: AppTypography.artistName.copyWith(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _controller.clear();
                                      setState(() => _query = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (trimmed.isEmpty) ...[
                // Recent Searches
                SliverToBoxAdapter(
                  child: Consumer<LibraryProvider>(
                    builder: (context, lib, _) {
                      if (lib.recentSearches.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Searches',
                              style: AppTypography.songList.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: lib.recentSearches.map((term) {
                                return InputChip(
                                  label: Text(term),
                                  backgroundColor: AppColors.surfaceElevated,
                                  side: const BorderSide(
                                    color: AppColors.borderSubtle,
                                  ),
                                  onPressed: () {
                                    _controller.text = term;
                                    setState(() => _query = term);
                                  },
                                  onDeleted: () =>
                                      lib.removeRecentSearch(term),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Text(
                      'Browse Moods & Genres',
                      style: AppTypography.playerSongTitle.copyWith(
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridCols,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.6,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final genre = LibraryData.genres[index];
                        return SpringButton(
                          pressedScale: 0.95,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  GenreDetailScreen(genre: genre),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: genre.gradient,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    right: -12,
                                    bottom: -12,
                                    child: Transform.rotate(
                                      angle: 0.35,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(
                                          genre.coverAsset,
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          genre.name,
                                          style: AppTypography.songList.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 17,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        SizedBox(
                                          width: 110,
                                          child: Text(
                                            genre.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.playbackTimer
                                                .copyWith(
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: (50 * index).ms, duration: 300.ms)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1, 1),
                            );
                      },
                      childCount: LibraryData.genres.length,
                    ),
                  ),
                ),
              ] else ...[
                if (matchedArtists.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text(
                        'Artists',
                        style: AppTypography.songList.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final artist = matchedArtists[index];
                        return ListTile(
                          leading: ClipOval(
                            child: Image.asset(
                              artist.avatarAsset,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(artist.name),
                          subtitle: Text(artist.genre),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ArtistProfileScreen(artistId: artist.id),
                            ),
                          ),
                        );
                      },
                      childCount: matchedArtists.length,
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Text(
                      matchedTracks.isEmpty
                          ? 'No matching tracks found'
                          : 'Tracks (${matchedTracks.length})',
                      style: AppTypography.songList.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final track = matchedTracks[index];
                      return TrackTile(
                        track: track,
                        onTap: () {
                          context
                              .read<LibraryProvider>()
                              .addRecentSearch(_query);
                          context.read<PlayerProvider>().playTrack(
                                track,
                                contextQueue: matchedTracks,
                              );
                        },
                      );
                    },
                    childCount: matchedTracks.length,
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 170)),
            ],
          );
        },
      ),
    );
  }
}
