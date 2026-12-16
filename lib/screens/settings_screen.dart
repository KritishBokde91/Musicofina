import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/data/library_data.dart';
import 'package:musicofina/models/music_models.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/screens/onboarding_screen.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<LibraryProvider>(
        builder: (context, lib, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _sectionTitle('Visuals & Theme'),
                  SwitchListTile(
                    title: const Text('Dynamic Album Art Colors'),
                    subtitle: const Text(
                      'Extract live ambient gradients from current cover art',
                    ),
                    value: lib.dynamicColors,
                    onChanged: lib.setDynamicColors,
                  ),
                  SwitchListTile(
                    title: const Text('High-Contrast Mode'),
                    subtitle: const Text(
                      'Boost text legibility over gradients',
                    ),
                    value: lib.highContrast,
                    onChanged: lib.setHighContrast,
                  ),
                  ListTile(
                    title: const Text('Visualizer Style'),
                    subtitle: Text(lib.visualizerStyle.name.toUpperCase()),
                    trailing: SegmentedButton<VisualizerStyle>(
                      segments: const [
                        ButtonSegment(
                          value: VisualizerStyle.bars,
                          label: Text('Bars'),
                        ),
                        ButtonSegment(
                          value: VisualizerStyle.wave,
                          label: Text('Wave'),
                        ),
                        ButtonSegment(
                          value: VisualizerStyle.orb,
                          label: Text('Orb'),
                        ),
                      ],
                      selected: {lib.visualizerStyle},
                      onSelectionChanged: (s) => lib.setVisualizerStyle(s.first),
                    ),
                  ),
                  const Divider(height: 28),
                  _sectionTitle('Playback'),
                  SwitchListTile(
                    title: const Text('Smooth Crossfade'),
                    subtitle: const Text('Blend transitions between tracks'),
                    value: lib.crossfade,
                    onChanged: lib.setCrossfade,
                  ),
                  SwitchListTile(
                    title: const Text('Gapless Playback'),
                    subtitle: const Text('Eliminate silence between album tracks'),
                    value: lib.gaplessPlayback,
                    onChanged: lib.setGaplessPlayback,
                  ),
                  const Divider(height: 28),
                  _sectionTitle('App & Licensing'),
                  ListTile(
                    leading: const Icon(Icons.replay_rounded),
                    title: const Text('Replay Onboarding'),
                    onTap: () async {
                      await lib.resetOnboarding();
                      if (!context.mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnboardingScreen(),
                        ),
                        (_) => false,
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: const Text('Audio & Image Credits'),
                    subtitle: const Text(
                      'Creative Commons & Unsplash licenses',
                    ),
                    onTap: () => _showCreditsDialog(context),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: AppTypography.navigation.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  void _showCreditsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo/musicofina_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Asset Credits & Licenses'),
          ],
        ),
        content: SizedBox(
          width: 420,
          height: 320,
          child: ListView(
            children: [
              const Text(
                'All bundled audio tracks are licensed under Creative Commons (CC BY-NC-SA 3.0 / CC BY-NC-ND 3.0) from Internet Archive. Images are sourced from Unsplash via Picsum.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              ...LibraryData.tracks.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• ${t.title} — ${t.artistName} (${t.license})',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
