import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/color_extractor.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class AlbumDetailScreen extends StatefulWidget {
  const AlbumDetailScreen({super.key, required this.albumId});

  final String albumId;

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  ExtractedPalette _palette = ColorExtractor.fallback;

  @override
  void initState() {
    super.initState();
    final album = LibraryData.albumById(widget.albumId);
    ColorExtractor.fromAsset(album.coverAsset).then((p) {
      if (mounted) setState(() => _palette = p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final album = LibraryData.albumById(widget.albumId);
    final tracks = LibraryData.tracksForIds(album.trackIds);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: _palette.mutedDark,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                album.title,
                style: AppTypography.playerSongTitle.copyWith(fontSize: 18),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(album.coverAsset, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          _palette.mutedDark.withValues(alpha: 0.94),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ArtistProfileScreen(artistId: album.artistId),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            album.artistName,
                            style: AppTypography.songList.copyWith(
                              color: _palette.vibrant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${album.genre} • ${album.year} • ${tracks.length} tracks',
                            style: AppTypography.playbackTimer.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SpringButton(
                    onTap: () =>
                        context.read<PlayerProvider>().playQueue(tracks),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _palette.vibrant,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.black,
                        size: 30,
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
      ),
    );
  }
}
