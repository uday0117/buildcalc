import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_localizations.dart';
import '../app_settings.dart';
import '../services/ad_service.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ad_banner.dart';
import 'home_dashboard_tab.dart';
import 'more_hub_screen.dart';
import 'planner_hub_screen.dart';
import 'project_management_screen.dart';
import 'settings_screen.dart';
import 'tools_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late AppSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
    AdService.preloadInterstitial();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      UpdateService.checkForUpdate(context);
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings) {
      _settings = widget.settings;
    }
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  void _handleThemeChanged(ThemeMode mode) {
    final nextSettings = _settings.copyWith(themeMode: mode);
    setState(() => _settings = nextSettings);
    widget.onSettingsChanged(nextSettings);
  }

  void _handleLocaleChanged(Locale? locale) {
    final nextSettings = _settings.copyWith(
      locale: locale,
      clearLocale: locale == null,
    );
    setState(() => _settings = nextSettings);
    widget.onSettingsChanged(nextSettings);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: _settings,
          onThemeChanged: _handleThemeChanged,
          onLocaleChanged: _handleLocaleChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.translate;

    final tabs = [
      HomeDashboardTab(
        onOpenTools: () => _selectTab(1),
        onOpenPlanner: () => _selectTab(2),
        onOpenProjects: () => _selectTab(3),
        onOpenSettings: _openSettings,
      ),
      const ToolsScreen(),
      const PlannerHubScreen(),
      const ProjectManagementScreen(embeddedInTab: true),
      MoreHubScreen(
        settings: _settings,
        onThemeChanged: _handleThemeChanged,
        onLocaleChanged: _handleLocaleChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: tabs),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppBannerAd(),
            NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _selectTab,
              backgroundColor: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurface,
              indicatorColor: AppColors.accent.withValues(alpha: 0.16),
              elevation: 0,
              height: 68,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(
                    Icons.home_rounded,
                    color: AppColors.accent,
                  ),
                  label: l10n(context, 'home'),
                ),
                const NavigationDestination(
                  icon: Icon(Icons.calculate_outlined),
                  selectedIcon: Icon(
                    Icons.calculate_rounded,
                    color: AppColors.accent,
                  ),
                  label: 'Tools',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.architecture_outlined),
                  selectedIcon: Icon(
                    Icons.architecture_rounded,
                    color: AppColors.accent,
                  ),
                  label: 'Planner',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(
                    Icons.folder_rounded,
                    color: AppColors.accent,
                  ),
                  label: 'Projects',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(
                    Icons.grid_view_rounded,
                    color: AppColors.accent,
                  ),
                  label: 'More',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
