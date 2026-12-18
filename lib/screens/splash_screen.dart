import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../app_localizations.dart';
import '../app_settings.dart';
import '../services/app_settings_service.dart';
import '../services/storage_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/buildcalc_logo.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.settings = const AppSettings(),
    required this.onSettingsChanged,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;
  Timer? _navigationTimer;
  String _version = '1.0.3';

  @override
  void initState() {
    super.initState();
    _loadVersion();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: AppMotion.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.15, 0.9, curve: AppMotion.easeOut),
          ),
        );

    _controller.forward();

    _navigationTimer = Timer(const Duration(milliseconds: 1450), () {
      _navigateNext();
    });
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    final results = await Future.wait([
      AppSettingsService.loadSettings(),
      StorageService.hasSeenOnboarding(),
    ]);
    if (!mounted) return;

    final latestSettings = results[0] as AppSettings;
    final hasSeenOnboarding = results[1] as bool;

    final Widget destination = hasSeenOnboarding
        ? HomeScreen(
            settings: latestSettings,
            onSettingsChanged: widget.onSettingsChanged,
          )
        : OnboardingScreen(
            settings: latestSettings,
            onSettingsChanged: widget.onSettingsChanged,
          );

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: AppMotion.effective(context, AppMotion.slow),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Keep default version string if unavailable
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final titleColor = isDark ? AppColors.textLight : AppColors.primary;
    final mutedColor = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Subtle architectural blueprint grid backdrop
          Positioned.fill(
            child: CustomPaint(
              painter: _BlueprintGridPainter(
                lineColor: (isDark ? Colors.white : AppColors.primary)
                    .withValues(alpha: isDark ? 0.035 : 0.045),
              ),
            ),
          ),

          // Center brand lockup
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BuildCalcLogo(size: 88, darkSurface: isDark),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'BuildCalc',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'PRO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.translate(context, 'professional'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: mutedColor,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom subtle progress indicator & version
          Positioned(
            left: 0,
            right: 0,
            bottom: 44,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 110,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        backgroundColor:
                            (isDark ? Colors.white : AppColors.primary)
                                .withValues(alpha: 0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'v$_version',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      color: mutedColor.withValues(alpha: 0.8),
                    ),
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

class _BlueprintGridPainter extends CustomPainter {
  final Color lineColor;

  _BlueprintGridPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    const step = 36.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
