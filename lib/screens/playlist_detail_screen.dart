import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/color_extractor.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:musicofina/widgets/track_tile.dart';
import 'package:provider/provider.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  ExtractedPalette _palette = ColorExtractor.fallback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPalette());
  }

  Future<void> _loadPalette() async {
    final lib = context.read<LibraryProvider>();
    final pl = lib.playlists.firstWhere(
      (p) => p.id == widget.playlistId,
      orElse: () => lib.playlists.first,
    );
    final extracted = await ColorExtractor.fromAsset(pl.coverAsset);
    if (mounted) {
      setState(() => _palette = extracted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<LibraryProvider>(
        builder: (context, lib, _) {
          final playlist = lib.playlists.firstWhere(
            (p) => p.id == widget.playlistId,
            orElse: () => lib.playlists.first,
          );
          final tracks = LibraryData.tracksForIds(playlist.trackIds);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: _palette.mutedDark,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    playlist.title,
                    style: AppTypography.playerSongTitle.copyWith(fontSize: 18),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(playlist.coverAsset, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.2),
                              _palette.mutedDark.withValues(alpha: 0.92),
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
                      Text(
                        playlist.subtitle,
                        style: AppTypography.artistName.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          SpringButton(
                            onTap: tracks.isEmpty
                                ? null
                                : () => context
                                    .read<PlayerProvider>()
                                    .playQueue(tracks),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: _palette.vibrant,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Play All',
                                    style: AppTypography.navigation.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SpringButton(
                            onTap: tracks.isEmpty
                                ? null
                                : () {
                                    final player =
                                        context.read<PlayerProvider>();
                                    if (!player.isShuffle) {
                                      player.toggleShuffle();
                                    }
                                    player.playQueue(tracks);
                                  },
                            child: GlassPill(
                              child: Row(
                                children: [
                                  const Icon(Icons.shuffle_rounded, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Shuffle',
                                    style: AppTypography.navigation,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
          );
        },
      ),
    );
  }
}
