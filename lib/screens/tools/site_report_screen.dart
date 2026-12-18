import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/analytics_service.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/calculator_header.dart';
import '../../widgets/empty_state.dart';

class _SiteReportEntry {
  final String id;
  final String siteName;
  final String weather;
  final int workers;
  final String summary;
  final DateTime date;

  const _SiteReportEntry({
    required this.id,
    required this.siteName,
    required this.weather,
    required this.workers,
    required this.summary,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'siteName': siteName,
        'weather': weather,
        'workers': workers,
        'summary': summary,
        'date': date.toIso8601String(),
      };

  factory _SiteReportEntry.fromJson(Map<String, dynamic> json) => _SiteReportEntry(
        id: json['id'] as String,
        siteName: json['siteName'] as String,
        weather: json['weather'] as String? ?? 'Clear',
        workers: (json['workers'] as num?)?.toInt() ?? 0,
        summary: json['summary'] as String? ?? '',
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      );
}

class SiteReportScreen extends StatefulWidget {
  const SiteReportScreen({super.key});

  @override
  State<SiteReportScreen> createState() => _SiteReportScreenState();
}

class _SiteReportScreenState extends State<SiteReportScreen> {
  static const String _prefsKey = 'daily_site_reports_v1';
  List<_SiteReportEntry> _reports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logEvent('tool_opened', parameters: {'tool': 'site_report'});
    _loadReports();
  }

  Future<void> _loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _reports = list
            .map((e) => _SiteReportEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_reports.map((r) => r.toJson()).toList()),
    );
  }

  void _openAddDialog() {
    final siteCtrl = TextEditingController();
    final workersCtrl = TextEditingController(text: '6');
    final summaryCtrl = TextEditingController();
    String weather = 'Clear';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'New Daily Site Report',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: siteCtrl,
                      decoration: const InputDecoration(labelText: 'Project / Site Name'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: weather,
                            decoration: const InputDecoration(labelText: 'Weather'),
                            items: const ['Clear', 'Cloudy', 'Rainy', 'Hot']
                                .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setModalState(() => weather = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: workersCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Workers on Site'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: summaryCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Work Completed & Materials Used',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        final site = siteCtrl.text.trim();
                        if (site.isEmpty) return;
                        final entry = _SiteReportEntry(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          siteName: site,
                          weather: weather,
                          workers: int.tryParse(workersCtrl.text) ?? 0,
                          summary: summaryCtrl.text.trim(),
                          date: DateTime.now(),
                        );
                        setState(() => _reports.insert(0, entry));
                        await _persist();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save Report'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _shareEntry(_SiteReportEntry entry) {
    final formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(entry.date);
    Share.share(
      'Daily Site Report — ${entry.siteName}\n'
      'Date: $formattedDate\n'
      'Weather: ${entry.weather} | Workers: ${entry.workers}\n\n'
      'Summary:\n${entry.summary.isEmpty ? 'No notes recorded.' : entry.summary}\n\n'
      'Logged with BuildCalc: ${ReviewService.playStoreUrl}',
      subject: 'Daily Site Report - ${entry.siteName}',
    );
    ReviewService.checkAndPromptReview(highValue: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Site Reports')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Log'),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _reports.isEmpty
                    ? EmptyStateView(
                        icon: Icons.assignment_rounded,
                        title: 'No site reports yet',
                        message:
                            'Log daily weather, workforce count, and work progress offline.',
                        actionLabel: 'Create First Report',
                        onAction: _openAddDialog,
                      )
                    : ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          const CalculatorHeader(
                            icon: Icons.assignment_rounded,
                            iconColor: AppColors.primary,
                            title: 'Site Progress Log',
                            description:
                                'Track daily work, crew size, and share with clients',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ..._reports.map((r) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(
                                  r.siteName,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  '${DateFormat('MMM dd, yyyy').format(r.date)} • ${r.weather} • ${r.workers} workers\n${r.summary}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(Icons.share_rounded, color: AppColors.accent),
                                  onPressed: () => _shareEntry(r),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
          ),
          const SafeArea(top: false, child: AppBannerAd()),
        ],
      ),
    );
  }
}
