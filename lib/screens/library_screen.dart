import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/screens/album_detail_screen.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/screens/liked_songs_screen.dart';
import 'package:musicofina/screens/playlist_detail_screen.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _filter = 'All';
  bool _sortAlpha = false;

  static const _filters = ['All', 'Playlists', 'Albums', 'Artists'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer<LibraryProvider>(
        builder: (context, lib, _) {
          final playlists = List.of(lib.playlists);
          final albums = List.of(LibraryData.albums);
          final artists = List.of(LibraryData.artists);

          if (_sortAlpha) {
            playlists.sort((a, b) => a.title.compareTo(b.title));
            albums.sort((a, b) => a.title.compareTo(b.title));
            artists.sort((a, b) => a.name.compareTo(b.name));
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your Library',
                          style: AppTypography.playlistHeading,
                        ),
                      ),
                      SpringButton(
                        onTap: () => setState(() => _sortAlpha = !_sortAlpha),
                        child: GlassPill(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.sort_rounded, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                _sortAlpha ? 'A–Z' : 'Recent',
                                style: AppTypography.playbackTimer,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SpringButton(
                        onTap: () => _showCreatePlaylistDialog(context, lib),
                        child: const GlassPill(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.add_rounded, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final f = _filters[i];
                      final selected = _filter == f;
                      return ChoiceChip(
                        label: Text(f),
                        selected: selected,
                        onSelected: (_) => setState(() => _filter = f),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceElevated,
                        labelStyle: AppTypography.navigation.copyWith(
                          color: selected ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // Pinned Liked Songs Card
              if (_filter == 'All' || _filter == 'Playlists')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: SpringButton(
                      pressedScale: 0.98,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LikedSongsScreen(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4C2A85), Color(0xFF1F3B6D)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: AppColors.coral,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Liked Songs',
                                    style: AppTypography.songList.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${lib.likedTracks.length} saved tracks',
                                    style: AppTypography.navigation.copyWith(
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white70,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              if (_filter == 'All' || _filter == 'Playlists')
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final pl = playlists[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            pl.coverAsset,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(pl.title, style: AppTypography.songList),
                        subtitle: Text(
                          'Playlist • ${pl.trackIds.length} tracks',
                          style: AppTypography.navigation.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                PlaylistDetailScreen(playlistId: pl.id),
                          ),
                        ),
                      );
                    },
                    childCount: playlists.length,
                  ),
                ),

              if (_filter == 'All' || _filter == 'Albums')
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
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            album.coverAsset,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(album.title, style: AppTypography.songList),
                        subtitle: Text(
                          'Album • ${album.artistName}',
                          style: AppTypography.navigation.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AlbumDetailScreen(albumId: album.id),
                          ),
                        ),
                      );
                    },
                    childCount: albums.length,
                  ),
                ),

              if (_filter == 'All' || _filter == 'Artists')
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final artist = artists[index];
                      final following = lib.isFollowing(artist.id);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: ClipOval(
                          child: Image.asset(
                            artist.avatarAsset,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(artist.name, style: AppTypography.songList),
                        subtitle: Text(
                          following ? 'Following • ${artist.genre}' : artist.genre,
                          style: AppTypography.navigation.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ArtistProfileScreen(artistId: artist.id),
                          ),
                        ),
                      );
                    },
                    childCount: artists.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 170)),
            ],
          );
        },
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, LibraryProvider lib) {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('New Playlist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Playlist name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: subCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              lib.createPlaylist(titleCtrl.text, subCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
