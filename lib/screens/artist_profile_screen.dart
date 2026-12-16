import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/album_detail_screen.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class ArtistProfileScreen extends StatelessWidget {
  const ArtistProfileScreen({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context) {
    final artist = LibraryData.artistById(artistId);
    final tracks = LibraryData.tracks
        .where((t) => t.artistId == artist.id)
        .toList();
    final albums = LibraryData.albums
        .where((a) => a.artistId == artist.id)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.surface,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(artist.name, style: AppTypography.playerSongTitle),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(artist.bannerAsset, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          AppColors.background,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          artist.avatarAsset,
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
                            Text(
                              '${artist.monthlyListeners} monthly listeners',
                              style: AppTypography.navigation.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              artist.genre,
                              style: AppTypography.playbackTimer.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Consumer<LibraryProvider>(
                        builder: (context, lib, _) {
                          final following = lib.isFollowing(artist.id);
                          return SpringButton(
                            onTap: () => lib.toggleFollowArtist(artist.id),
                            child: GlassPill(
                              backgroundColor: following
                                  ? AppColors.primary.withValues(alpha: 0.22)
                                  : AppColors.pillBackground,
                              borderColor: following
                                  ? AppColors.primary
                                  : AppColors.borderSubtle,
                              child: Text(
                                following ? 'Following' : 'Follow',
                                style: AppTypography.navigation.copyWith(
                                  color: following
                                      ? AppColors.primary
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    artist.bio,
                    style: AppTypography.artistName.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Popular Tracks',
                    style: AppTypography.playerSongTitle.copyWith(fontSize: 19),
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
          if (albums.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'Discography',
                  style: AppTypography.playerSongTitle.copyWith(fontSize: 19),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final album = albums[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        album.coverAsset,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(album.title, style: AppTypography.songList),
                    subtitle: Text('${album.year} • ${album.genre}'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AlbumDetailScreen(albumId: album.id),
                      ),
                    ),
                  );
                },
                childCount: albums.length,
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 60)),
        ],
      ),
    );
  }
}
