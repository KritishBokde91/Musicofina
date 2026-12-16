import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/library_provider.dart';
import 'package:musicofina/screens/main_shell.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:musicofina/widgets/spring_button.dart';
import 'package:provider/provider.dart';

/// 3-page full-bleed atmospheric onboarding inspired by the misty mountain UI reference.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;
  final Set<String> _selectedMoods = {'Ambient', 'Electronic'};

  static const _slides = [
    (
      title: 'THE MISTY\nSOUNDSCAPES',
      subtitle: 'Atmospheric audio curated for deep focus, midnight drives, and pure immersion.',
      image: 'assets/images/backgrounds/bg_misty_ridge.jpg',
    ),
    (
      title: 'DYNAMIC\nCOLOR AURORA',
      subtitle: 'Every track paints your screen with live colors extracted straight from its cover art.',
      image: 'assets/images/backgrounds/bg_aurora_night.jpg',
    ),
    (
      title: 'CHOOSE YOUR\nSONIC MOODS',
      subtitle: 'Pick a few vibes to personalize your home mix — you can change this anytime.',
      image: 'assets/images/backgrounds/bg_cascade_mist.jpg',
    ),
  ];

  static const _moods = [
    'Ambient',
    'Electronic',
    'Lo-Fi',
    'Focus',
    'Acoustic',
    'Chill',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<LibraryProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(slide.image, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.55),
                          AppColors.background.withValues(alpha: 0.96),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassPill(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.asset(
                                'assets/images/logo/musicofina_logo.png',
                                width: 22,
                                height: 22,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'MUSICOFINA',
                              style: AppTypography.navigation.copyWith(
                                letterSpacing: 2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SpringButton(
                        onTap: _finish,
                        child: GlassPill(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            'Skip',
                            style: AppTypography.navigation.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: Column(
                      key: ValueKey(_page),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _slides[_page].title,
                          style: AppTypography.heroHeading.copyWith(
                            fontSize: 38,
                            height: 1.08,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Text(
                            _slides[_page].subtitle,
                            style: AppTypography.artistName.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_page == 2) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _moods.map((mood) {
                        final selected = _selectedMoods.contains(mood);
                        return SpringButton(
                          onTap: () {
                            setState(() {
                              if (selected && _selectedMoods.length > 1) {
                                _selectedMoods.remove(mood);
                              } else {
                                _selectedMoods.add(mood);
                              }
                            });
                          },
                          child: GlassPill(
                            backgroundColor: selected
                                ? AppColors.primary.withValues(alpha: 0.85)
                                : AppColors.pillBackground,
                            borderColor: selected
                                ? AppColors.primary
                                : AppColors.borderSubtle,
                            child: Text(
                              mood,
                              style: AppTypography.navigation.copyWith(
                                color: selected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Row(
                        children: List.generate(_slides.length, (i) {
                          final active = i == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            margin: const EdgeInsets.only(right: 8),
                            width: active ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : Colors.white30,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      SpringButton(
                        onTap: () {
                          if (_page < _slides.length - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOutCubic,
                            );
                          } else {
                            _finish();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _page == _slides.length - 1
                                    ? 'Start Listening'
                                    : 'Next',
                                style: AppTypography.songList.copyWith(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.black,
                                size: 18,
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
        ],
      ),
    );
  }
}
