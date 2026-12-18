import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_localizations.dart';
import '../app_settings.dart';
import '../services/ad_service.dart';
import '../services/review_service.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';
import '../widgets/buildcalc_logo.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onThemeChanged,
    required this.onLocaleChanged,
  });

  final AppSettings settings;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.0.3';
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
    _checkPrivacyOptions();
  }

  Future<void> _checkPrivacyOptions() async {
    final required = await AdService.isPrivacyOptionsRequired();
    if (!mounted) return;
    setState(() => _privacyOptionsRequired = required);
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = '${info.version}+${info.buildNumber}');
    } catch (_) {
      // Keep default
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open link')));
    }
  }

  Future<void> _shareApp() async {
    await Share.share(
      'Check out BuildCalc - Construction Calculator & 2D/3D Floor Planner!\n\n'
      'Download now: https://play.google.com/store/apps/details?id=com.uksolutions.buildcalc',
      subject: 'BuildCalc - Construction Calculator',
    );
  }

  void _showThemeDialog() {
    final options = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.translate(context, 'theme')),
        content: SizedBox(
          width: 260,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((mode) {
              final label = mode == ThemeMode.system
                  ? AppLocalizations.translate(context, 'system')
                  : mode == ThemeMode.light
                  ? AppLocalizations.translate(context, 'light')
                  : AppLocalizations.translate(context, 'dark');
              final isSelected = widget.settings.themeMode == mode;

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: isSelected ? AppColors.accent : Colors.grey,
                ),
                title: Text(label),
                onTap: () {
                  widget.onThemeChanged(mode);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final activeLocale = widget.settings.locale;
            final isSystem = activeLocale == null;
            final deviceLanguage = Localizations.localeOf(context).languageCode;
            final deviceLangName = AppLocalizations.getNativeName(
              deviceLanguage,
            );

            final filteredLanguages = AppLocalizations.supportedLanguages.where(
              (l) {
                if (query.trim().isEmpty) return true;
                final q = query.toLowerCase().trim();
                return l.nativeName.toLowerCase().contains(q) ||
                    l.englishName.toLowerCase().contains(q) ||
                    l.code.toLowerCase().contains(q);
              },
            ).toList();

            return AlertDialog(
              title: Text(AppLocalizations.translate(context, 'language')),
              contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
              content: SizedBox(
                width: double.maxFinite,
                height: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: AppLocalizations.translate(
                            context,
                            'searchCalculators',
                          ),
                          prefixIcon: const Icon(Icons.search, size: 20),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) => setDialogState(() => query = val),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          if (query.trim().isEmpty) ...[
                            ListTile(
                              leading: Icon(
                                isSystem
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: isSystem
                                    ? AppColors.accent
                                    : Colors.grey,
                              ),
                              title: Text(
                                AppLocalizations.translate(
                                  context,
                                  'systemDefault',
                                ),
                              ),
                              subtitle: Text(
                                '${AppLocalizations.translate(context, 'followSystem')} ($deviceLangName)',
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () {
                                widget.onLocaleChanged(null);
                                Navigator.pop(dialogContext);
                              },
                            ),
                            const Divider(height: 1),
                          ],
                          ...filteredLanguages.map((lang) {
                            final isSelected =
                                !isSystem &&
                                activeLocale.languageCode == lang.code;
                            return ListTile(
                              leading: Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: isSelected
                                    ? AppColors.accent
                                    : Colors.grey,
                              ),
                              title: Text(lang.nativeName),
                              subtitle: Text(
                                lang.englishName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              onTap: () {
                                widget.onLocaleChanged(Locale(lang.code));
                                Navigator.pop(dialogContext);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(AppLocalizations.translate(context, 'cancel')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _themeLabel(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return AppLocalizations.translate(context, 'dark');
      case ThemeMode.light:
        return AppLocalizations.translate(context, 'light');
      case ThemeMode.system:
        return AppLocalizations.translate(context, 'system');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;

    final currentLangLabel = widget.settings.locale == null
        ? '${AppLocalizations.translate(context, 'systemDefault')} (${AppLocalizations.getNativeName(Localizations.localeOf(context).languageCode)})'
        : AppLocalizations.getNativeName(widget.settings.locale!.languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.translate(context, 'settings')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SectionLabel('Appearance', textMuted),
          _SettingsCard(
            surface: surface,
            borderColor: borderColor,
            children: [
              _SettingsTile(
                icon: Icons.palette_outlined,
                title: AppLocalizations.translate(context, 'theme'),
                subtitle: _themeLabel(context, widget.settings.themeMode),
                onTap: _showThemeDialog,
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('Preferences', textMuted),
          _SettingsCard(
            surface: surface,
            borderColor: borderColor,
            children: [
              _SettingsTile(
                icon: Icons.language_rounded,
                title: AppLocalizations.translate(context, 'language'),
                subtitle: currentLangLabel,
                onTap: _showLanguageDialog,
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              _SettingsTile(
                icon: Icons.straighten_rounded,
                title: 'Measurement Units',
                subtitle: 'Selectable per calculator (Metric & Imperial)',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Each calculator & floor plan supports Metric and Imperial unit switching directly.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('App', textMuted),
          _SettingsCard(
            surface: surface,
            borderColor: borderColor,
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: AppLocalizations.translate(context, 'about'),
                subtitle: 'Version $_version',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: AppLocalizations.translate(
                      context,
                      'appName',
                    ),
                    applicationVersion: _version,
                    applicationIcon: BuildCalcLogo(
                      size: 44,
                      darkSurface: isDark,
                    ),
                    children: const [
                      Text(
                        'Professional construction calculator, 2D/3D floor planner, and material estimator.',
                      ),
                    ],
                  );
                },
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              _SettingsTile(
                icon: Icons.share_outlined,
                title: AppLocalizations.translate(context, 'share'),
                onTap: _shareApp,
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              _SettingsTile(
                icon: Icons.star_outline_rounded,
                title: AppLocalizations.translate(context, 'rateUs'),
                subtitle: AppLocalizations.translate(context, 'appRating'),
                onTap: () => ReviewService.requestReview(),
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              _SettingsTile(
                icon: Icons.system_update_outlined,
                title: 'Check for Updates',
                onTap: () => UpdateService.checkForUpdate(context),
              ),
            ],
          ),
          const SizedBox(height: 18),

          _SectionLabel('Legal & Support', textMuted),
          _SettingsCard(
            surface: surface,
            borderColor: borderColor,
            children: [
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: AppLocalizations.translate(context, 'privacy'),
                onTap: () => _openUrl(
                  'https://uday0117.github.io/buildcalc/privacy_policy.html',
                ),
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              if (_privacyOptionsRequired) ...[
                _SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  title: 'Privacy & Ad Consent',
                  subtitle: 'Manage personalized advertising preferences',
                  onTap: () => AdService.showPrivacyOptionsForm(),
                ),
                Divider(height: 1, indent: 56, color: borderColor),
              ],
              _SettingsTile(
                icon: Icons.description_outlined,
                title: AppLocalizations.translate(context, 'terms'),
                onTap: () => _openUrl(
                  'https://uday0117.github.io/buildcalc/terms_and_conditions.html',
                ),
              ),
              Divider(height: 1, indent: 56, color: borderColor),
              _SettingsTile(
                icon: Icons.mail_outline_rounded,
                title: 'Contact Support & Feedback',
                onTap: () => _openUrl(
                  'mailto:support@uksolutions.in?subject=BuildCalc%20Feedback%20(v$_version)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'BuildCalc v$_version • ${AppLocalizations.translate(context, 'madeBy')}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionLabel(this.text, this.color);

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

class _SettingsCard extends StatelessWidget {
  final Color surface;
  final Color borderColor;
  final List<Widget> children;

  const _SettingsCard({
    required this.surface,
    required this.borderColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Icon(icon, color: AppColors.accent, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(fontSize: 12))
          : null,
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}
