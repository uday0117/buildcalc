import 'package:flutter/material.dart';

import '../app_localizations.dart';
import '../app_settings.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'quotations/quotations_list_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'tools/formula_center_screen.dart';
import 'tools/material_prices_screen.dart';
import 'tools/site_report_screen.dart';
import 'tools/unit_converter_screen.dart';
import 'vastu/vastu_checker_screen.dart';

class MoreHubScreen extends StatelessWidget {
  final AppSettings settings;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Locale?> onLocaleChanged;

  const MoreHubScreen({
    super.key,
    required this.settings,
    required this.onThemeChanged,
    required this.onLocaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.textLight : AppColors.textDark;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Text(
            'More',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Records, engineering utilities & preferences',
            style: TextStyle(fontSize: 13, color: textMuted),
          ),
          const SizedBox(height: 18),

          _SectionTitle('Records & Bookmarks', textMuted),
          _GroupedList(
            surface: surface,
            borderColor: borderColor,
            items: [
              _HubRow(
                icon: Icons.history_rounded,
                color: AppColors.primary,
                title: AppLocalizations.translate(context, 'history'),
                subtitle: 'View and reopen past calculations',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
              ),
              _HubRow(
                icon: Icons.bookmark_outline_rounded,
                color: AppColors.accent,
                title: AppLocalizations.translate(context, 'saved'),
                subtitle: 'Bookmarked calculations & estimates',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SavedScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionTitle('Field & Engineering Utilities', textMuted),
          _GroupedList(
            surface: surface,
            borderColor: borderColor,
            items: [
              _HubRow(
                icon: Icons.swap_horiz_rounded,
                color: const Color(0xFF0284C7),
                title: 'Engineering Unit Converter',
                subtitle: 'Length, area, volume, weight & pressure',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UnitConverterScreen(),
                  ),
                ),
              ),
              _HubRow(
                icon: Icons.sell_outlined,
                color: const Color(0xFF15803D),
                title: 'Material Price Calculator',
                subtitle: 'Live local unit rates & cost reference',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MaterialPricesScreen(),
                  ),
                ),
              ),
              _HubRow(
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF7C3AED),
                title: 'Engineering Formula Library',
                subtitle: 'Civil formulas, mix ratios & rebar weights',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FormulaCenterScreen(),
                  ),
                ),
              ),
              _HubRow(
                icon: Icons.receipt_long_rounded,
                color: AppColors.accent,
                title: 'Contractor Quotations',
                subtitle: 'Generate client PDF quotes & invoices',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const QuotationsListScreen(),
                  ),
                ),
              ),
              _HubRow(
                icon: Icons.fact_check_outlined,
                color: const Color(0xFF0F766E),
                title: 'Daily Site Report',
                subtitle: 'Log daily labor, materials & progress',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SiteReportScreen()),
                ),
              ),
              _HubRow(
                icon: Icons.explore_outlined,
                color: const Color(0xFFD97706),
                title: 'Vastu Shastra Checker',
                subtitle: 'Compass & room orientation audit',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VastuCheckerScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionTitle('App Preferences', textMuted),
          _GroupedList(
            surface: surface,
            borderColor: borderColor,
            items: [
              _HubRow(
                icon: Icons.settings_outlined,
                color: AppColors.primary,
                title: AppLocalizations.translate(context, 'settings'),
                subtitle: 'Theme, 24 languages, units, privacy & about',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      settings: settings,
                      onThemeChanged: onThemeChanged,
                      onLocaleChanged: onLocaleChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionTitle(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: color,
        ),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  final Color surface;
  final Color borderColor;
  final List<_HubRow> items;

  const _GroupedList({
    required this.surface,
    required this.borderColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                Divider(height: 1, indent: 56, color: borderColor),
            ],
          );
        }),
      ),
    );
  }
}

class _HubRow {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HubRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}
