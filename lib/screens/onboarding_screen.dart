import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_settings.dart';
import '../services/storage_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/buildcalc_logo.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      tag: 'CONSTRUCTION CALCULATORS',
      title: 'Precision Material & Cost Estimates',
      description:
          'Calculate cement bags, bricks, steel rebar, sand, tiles, paint, staircases, and excavation with verified engineering formulas.',
      highlights: [
        '10+ civil & structural calculators',
        'Metric & imperial unit support',
        'Instant breakdowns & saved history',
      ],
      icon: Icons.calculate_rounded,
      accentColor: AppColors.accent,
    ),
    _OnboardingSlide(
      tag: '2D & 3D FLOOR PLANNING',
      title: 'Draft Blueprints & Preview in 3D',
      description:
          'Design custom rooms, doors, and windows on an interactive 2D CAD canvas or start from ready-made 1–4 BHK templates.',
      highlights: [
        'Snap-to-grid 2D CAD workspace',
        'Real-time 3D orbit & cutaway views',
        'Front Elevation Studio & comparison',
      ],
      icon: Icons.architecture_rounded,
      accentColor: Color(0xFF0284C7),
    ),
    _OnboardingSlide(
      tag: 'PROJECT & BOQ WORKFLOW',
      title: 'Manage Budgets & Export Reports',
      description:
          'Track site expenses, material requirements, and milestones per project—and share clean PDF & image reports with clients.',
      highlights: [
        'Active project budget tracking',
        'Automatic Bill of Quantities (BOQ)',
        'Works 100% offline on site',
      ],
      icon: Icons.assignment_turned_in_rounded,
      accentColor: Color(0xFF15803D),
    ),
  ];

  Future<void> _completeOnboarding() async {
    HapticFeedback.lightImpact();
    await StorageService.setSeenOnboarding(true);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: AppMotion.effective(context, AppMotion.normal),
        pageBuilder: (context, animation, secondaryAnimation) => HomeScreen(
          settings: widget.settings,
          onSettingsChanged: widget.onSettingsChanged,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: AppMotion.effective(context, AppMotion.normal),
        curve: AppMotion.easeOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final textPrimary = isDark ? AppColors.textLight : AppColors.textDark;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with logo and Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      BuildCalcLogo(size: 32, darkSurface: isDark),
                      const SizedBox(width: 10),
                      Text(
                        'BuildCalc',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : AppColors.primary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Slide content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Architectural visual hero
                        _OnboardingIllustration(slide: slide, isDark: isDark),
                        const SizedBox(height: 28),
                        Text(
                          slide.tag,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: slide.accentColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          slide.title,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.5,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.description,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: textMuted,
                          ),
                        ),
                        const SizedBox(height: 22),
                        ...slide.highlights.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: slide.accentColor.withValues(
                                      alpha: 0.14,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: slide.accentColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom indicator + CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_slides.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.easeOut,
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.accent
                              : (isDark
                                    ? Colors.white24
                                    : const Color(0xFFCBD5E1)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(
                      isLast
                          ? Icons.rocket_launch_rounded
                          : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(isLast ? 'Get Started' : 'Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingIllustration extends StatelessWidget {
  final _OnboardingSlide slide;
  final bool isDark;

  const _OnboardingIllustration({required this.slide, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(
                painter: _OnboardingGridPainter(
                  color: slide.accentColor.withValues(alpha: 0.08),
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: slide.accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: slide.accentColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(slide.icon, size: 42, color: slide.accentColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingGridPainter extends CustomPainter {
  final Color color;

  _OnboardingGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _OnboardingSlide {
  final String tag;
  final String title;
  final String description;
  final List<String> highlights;
  final IconData icon;
  final Color accentColor;

  const _OnboardingSlide({
    required this.tag,
    required this.title,
    required this.description,
    required this.highlights,
    required this.icon,
    required this.accentColor,
  });
}
