import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/artist_profile_screen.dart';
import 'package:musicofina/screens/settings_screen.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

class ProfileStatsScreen extends StatelessWidget {
  const ProfileStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Consumer2<PlayerProvider, LibraryProvider>(
        builder: (context, player, lib, _) {
          final accent =
              lib.dynamicColors ? player.palette.vibrant : AppColors.primary;
          final minutes = (player.listeningSeconds / 60).round();
          final genreEntries = player.genrePlayCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final maxGenre =
              genreEntries.isNotEmpty ? genreEntries.first.value : 1;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [accent, AppColors.secondary],
                          ),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.black,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Listener Profile',
                              style: AppTypography.playlistHeading.copyWith(
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              'Sonic Explorer • ${lib.followedArtistIds.length} following',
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
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                        child: const GlassPill(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.settings_rounded, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Stats Summary Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Minutes',
                          value: '$minutes',
                          accent: accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Played',
                          value: '${player.tracksPlayed}',
                          accent: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Liked',
                          value: '${lib.likedTrackIds.length}',
                          accent: AppColors.coral,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Top Genres Breakdown
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: Text(
                    'Top Genres',
                    style: AppTypography.playerSongTitle.copyWith(fontSize: 20),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final entry = genreEntries[index];
                      final ratio = (entry.value / maxGenre).clamp(0.1, 1.0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key, style: AppTypography.navigation),
                                Text(
                                  '${entry.value} plays',
                                  style: AppTypography.playbackTimer.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: AppColors.surfaceElevated,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(accent),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: genreEntries.length,
                  ),
                ),
              ),

              // Followed Artists
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Text(
                    'Favorite Artists',
                    style: AppTypography.playerSongTitle.copyWith(fontSize: 20),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final artist = LibraryData.artists[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: ClipOval(
                        child: Image.asset(
                          artist.avatarAsset,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(artist.name, style: AppTypography.songList),
                      subtitle: Text(artist.genre),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ArtistProfileScreen(artistId: artist.id),
                        ),
                      ),
                    );
                  },
                  childCount: LibraryData.artists.length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 170)),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return GlassPill(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.playlistHeading.copyWith(
              color: accent,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.playbackTimer.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
