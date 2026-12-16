import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/core/utils/formatters.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/album_detail_screen.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/screens/playlist_detail_screen.dart';
import 'package:musicofina/screens/settings_screen.dart';
import 'package:musicofina/screens/sleep_timer_screen.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.select<PlayerProvider, Color>(
      (p) => p.palette.vibrant,
    );
    final mutedDark = context.select<PlayerProvider, Color>(
      (p) => p.palette.mutedDark,
    );
    final dynamicColors = context.select<LibraryProvider, bool>(
      (l) => l.dynamicColors,
    );
    final effectiveAccent = dynamicColors ? accent : AppColors.primary;
    final effectiveBg = dynamicColors ? mutedDark : AppColors.surfaceElevated;

    final heroPlaylist = LibraryData.playlists.first;

    return Stack(
      children: [
        // Dynamic ambient aura
        AnimatedContainer(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.0, -0.85),
              radius: 1.25,
              colors: [
                effectiveBg.withValues(alpha: 0.95),
                effectiveAccent.withValues(alpha: 0.12),
                AppColors.background,
              ],
              stops: const [0.0, 0.45, 0.9],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > AppBreakpoints.tablet;
              final quickCols = constraints.maxWidth > AppBreakpoints.desktop
                  ? 4
                  : (isWide ? 3 : 2);

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  timeOfDayGreeting(),
                                  style: AppTypography.playlistHeading,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Ready for atmospheric sound',
                                  style: AppTypography.navigation.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SpringButton(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SleepTimerScreen(),
                              ),
                            ),
                            child: GlassPill(
                              padding: const EdgeInsets.all(10),
                              child: Selector<PlayerProvider, bool>(
                                selector: (_, p) => p.hasSleepTimer,
                                builder: (_, active, _) => Icon(
                                  Icons.bedtime_rounded,
                                  size: 20,
                                  color: active
                                      ? effectiveAccent
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SpringButton(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                            child: const GlassPill(
                              padding: EdgeInsets.all(10),
                              child: Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Editorial Hero Card inspired by "THE MISTY MOUNTAINS" reference
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _HeroFeaturedCard(
                        playlist: heroPlaylist,
                        accent: effectiveAccent,
                      ),
                    ).animate().fadeIn(duration: 450.ms).slideY(
                          begin: 0.08,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),
                  ),

                  // Quick Picks Grid
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                      child: Text(
                        'Quick Picks',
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
                        crossAxisCount: quickCols,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 3.1,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final track = LibraryData.tracks[index];
                          return _QuickPickTile(
                            track: track,
                            accent: effectiveAccent,
                          )
                              .animate()
                              .fadeIn(
                                delay: (60 * index).ms,
                                duration: 350.ms,
                              )
                              .slideX(begin: 0.05, end: 0);
                        },
                        childCount: 6,
                      ),
                    ),
                  ),

                  // Recently Played Carousel
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Jump Back In',
                      subtitle: 'Your recent rotation',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 196,
                      child: Selector<PlayerProvider, List<Track>>(
                        selector: (_, p) => p.recentTracks,
                        builder: (context, recents, _) {
                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: recents.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final track = recents[index];
                              return _SquareMediaCard(
                                title: track.title,
                                subtitle: track.artistName,
                                imageAsset: track.coverAsset,
                                onTap: () => context
                                    .read<PlayerProvider>()
                                    .playTrack(track),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // Curated Playlists
                  const SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Curated For You',
                      subtitle: 'Bespoke mood mixes',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 204,
                      child: Selector<LibraryProvider, List<Playlist>>(
                        selector: (_, l) => l.playlists,
                        builder: (context, playlists, _) {
                          return ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: playlists.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final pl = playlists[index];
                              return _SquareMediaCard(
                                title: pl.title,
                                subtitle: pl.subtitle,
                                imageAsset: pl.coverAsset,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        PlaylistDetailScreen(playlistId: pl.id),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // Featured Albums
                  const SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Popular Albums',
                      subtitle: 'Full-length Creative Commons releases',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 196,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: LibraryData.albums.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final album = LibraryData.albums[index];
                          return _SquareMediaCard(
                            title: album.title,
                            subtitle: '${album.artistName} • ${album.year}',
                            imageAsset: album.coverAsset,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    AlbumDetailScreen(albumId: album.id),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Artists
                  const SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: 'Featured Artists',
                      subtitle: 'Independent creators',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 168,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: LibraryData.artists.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final artist = LibraryData.artists[index];
                          return SpringButton(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ArtistProfileScreen(artistId: artist.id),
                              ),
                            ),
                            child: SizedBox(
                              width: 112,
                              child: Column(
                                children: [
                                  ClipOval(
                                    child: Image.asset(
                                      artist.avatarAsset,
                                      width: 104,
                                      height: 104,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    artist.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.navigation.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Bottom clearance for floating mini-player + pill nav
                  const SliverToBoxAdapter(child: SizedBox(height: 170)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeroFeaturedCard extends StatelessWidget {
  const _HeroFeaturedCard({
    required this.playlist,
    required this.accent,
  });

  final Playlist playlist;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlaylistDetailScreen(playlistId: playlist.id),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: 240,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/backgrounds/bg_misty_ridge.jpg',
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      Colors.black.withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassPill(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        'FEATURED MIX',
                        style: AppTypography.playbackTimer.copyWith(
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'THE MISTY\nMOUNTAINS',
                      style: AppTypography.heroHeading.copyWith(
                        fontSize: 28,
                        height: 1.05,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SpringButton(
                          onTap: () {
                            final tracks =
                                LibraryData.tracksForIds(playlist.trackIds);
                            context.read<PlayerProvider>().playQueue(tracks);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.black,
                                  size: 20,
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
                        const SizedBox(width: 10),
                        SpringButton(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PlaylistDetailScreen(playlistId: playlist.id),
                            ),
                          ),
                          child: GlassPill(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Text(
                              'More Info',
                              style: AppTypography.navigation.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickPickTile extends StatelessWidget {
  const _QuickPickTile({required this.track, required this.accent});

  final Track track;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isActive = context.select<PlayerProvider, bool>(
      (p) => p.currentTrack.id == track.id,
    );

    return SpringButton(
      pressedScale: 0.96,
      onTap: () => context.read<PlayerProvider>().playTrack(
            track,
            contextQueue: LibraryData.tracks,
          ),
      child: Container(
        decoration: BoxDecoration(
          color: isActive
              ? accent.withValues(alpha: 0.20)
              : AppColors.surfaceElevated.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? accent.withValues(alpha: 0.6)
                : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(11),
              ),
              child: Image.asset(
                track.coverAsset,
                width: 54,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  track.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.navigation.copyWith(
                    color: isActive ? accent : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.playerSongTitle.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.playbackTimer.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareMediaCard extends StatelessWidget {
  const _SquareMediaCard({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imageAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpringButton(
      pressedScale: 0.96,
      onTap: onTap,
      child: SizedBox(
        width: 144,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                imageAsset,
                width: 144,
                height: 144,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.navigation.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.playbackTimer.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
