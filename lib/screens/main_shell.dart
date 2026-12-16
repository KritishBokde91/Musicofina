import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/screens/home_screen.dart';
import 'package:musicofina/screens/library_screen.dart';
import 'package:musicofina/screens/profile_stats_screen.dart';
import 'package:musicofina/screens/search_screen.dart';
import 'package:musicofina/widgets/mini_player.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

/// Adaptive responsive root shell:
/// - Mobile (<= 600dp): floating frosted-glass pill bottom nav + docked MiniPlayer
/// - Tablet/Desktop (> 600dp): glassmorphic side NavigationRail + docked bottom player bar
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _screens = [
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    ProfileStatsScreen(),
  ];

  static const _navItems = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.search_rounded, activeIcon: Icons.search_rounded, label: 'Search'),
    (icon: Icons.library_music_outlined, activeIcon: Icons.library_music_rounded, label: 'Library'),
    (icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final accent = context.select<PlayerProvider, Color>(
      (p) => p.palette.vibrant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLarge = constraints.maxWidth > AppBreakpoints.tablet;
        if (isLarge) {
          return _buildLargeLayout(constraints.maxWidth, accent);
        }
        return _buildMobileLayout();
      },
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MiniPlayer(),
              const SizedBox(height: 10),
              _FloatingPillNavBar(
                selectedIndex: _selectedIndex,
                items: _navItems,
                onSelect: (i) => setState(() => _selectedIndex = i),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLargeLayout(double width, Color accent) {
    final extended = width >= AppBreakpoints.desktop;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: extended ? 220 : 84,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      right: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: extended
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/images/logo/musicofina_logo.png',
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              if (extended) ...[
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    'Musicofina',
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.songList.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        ...List.generate(_navItems.length, (i) {
                          final item = _navItems[i];
                          final active = i == _selectedIndex;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => setState(() => _selectedIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                padding: EdgeInsets.symmetric(
                                  horizontal: extended ? 14 : 0,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? accent.withValues(alpha: 0.16)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisAlignment: extended
                                      ? MainAxisAlignment.start
                                      : MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      active ? item.activeIcon : item.icon,
                                      color: active
                                          ? accent
                                          : AppColors.textSecondary,
                                    ),
                                    if (extended) ...[
                                      const SizedBox(width: 12),
                                      Text(
                                        item.label,
                                        style: AppTypography.navigation.copyWith(
                                          color: active
                                              ? AppColors.textPrimary
                                              : AppColors.textSecondary,
                                          fontWeight: active
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _screens,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: const MiniPlayer(isDesktopBar: true),
          ),
        ],
      ),
    );
  }
}

class _FloatingPillNavBar extends StatelessWidget {
  const _FloatingPillNavBar({
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<({IconData icon, IconData activeIcon, String label})> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = context.select<PlayerProvider, Color>(
      (p) => p.palette.vibrant,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.pillBackground,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final active = i == selectedIndex;
              return SpringButton(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? accent.withValues(alpha: 0.20)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? item.activeIcon : item.icon,
                        color: active ? accent : Colors.white70,
                        size: 22,
                      ),
                      if (active) ...[
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: AppTypography.navigation.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
