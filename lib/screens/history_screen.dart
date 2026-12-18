import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../app_localizations.dart';
import '../models/calculation.dart';
import '../models/calculator_item.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'tools_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Calculation> _history = [];
  String _searchQuery = '';
  String _selectedType = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await StorageService.getHistory();
    if (!mounted) return;
    setState(() {
      _history = history;
      _isLoading = false;
    });
  }

  Future<void> _deleteItem(String id) async {
    HapticFeedback.lightImpact();
    await StorageService.removeFromHistory(id);
    await _loadHistory();
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.translate(context, 'clearHistory')),
        content: Text(
          AppLocalizations.translate(context, 'clearHistoryConfirm'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.translate(context, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(AppLocalizations.translate(context, 'clear')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.clearHistory();
      _loadHistory();
    }
  }

  void _shareCalculation(Calculation calc) {
    final item = CalculatorItem.findById(calc.type);
    final title = item?.localizedTitle(context) ?? calc.title;
    final buffer = StringBuffer('BuildCalc - $title\n');
    buffer.writeln(DateFormat('MMM d, yyyy • h:mm a').format(calc.timestamp));
    buffer.writeln('---');
    for (final e in calc.results.entries) {
      final val = e.value is num
          ? (e.value as num).toStringAsFixed(2)
          : e.value.toString();
      buffer.writeln('${e.key.replaceAll('_', ' ')}: $val');
    }
    Share.share(buffer.toString(), subject: title);
  }

  String _dateBucket(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return 'This Week';
    return DateFormat('MMMM yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.textLight : AppColors.textDark;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;

    final availableTypes = <String>{'all', ..._history.map((e) => e.type)};

    final filtered = _history.where((calc) {
      if (_selectedType != 'all' && calc.type != _selectedType) return false;
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final item = CalculatorItem.findById(calc.type);
        final title = (item?.localizedTitle(context) ?? calc.title)
            .toLowerCase();
        if (!title.contains(q) && !calc.type.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    // Group by date bucket while preserving order
    final grouped = <String, List<Calculation>>{};
    for (final c in filtered) {
      grouped.putIfAbsent(_dateBucket(c.timestamp), () => []).add(c);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.translate(context, 'history')),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              tooltip: AppLocalizations.translate(context, 'clearHistory'),
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _clearHistory,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
          ? EmptyStateView(
              icon: Icons.history_rounded,
              title: 'Your calculations will appear here',
              message:
                  'Every material estimate, area, or cost calculation you run is automatically logged here so you can reopen or share it anytime.',
              actionLabel: 'Explore Calculators',
              actionIcon: Icons.calculate_rounded,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(body: ToolsScreen()),
                  ),
                ).then((_) => _loadHistory());
              },
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Filter calculation history...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: textMuted,
                        size: 20,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                if (availableTypes.length > 2)
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: availableTypes.map((type) {
                        final selected = type == _selectedType;
                        final label = type == 'all'
                            ? 'All'
                            : (CalculatorItem.findById(
                                    type,
                                  )?.localizedTitle(context) ??
                                  type);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : textPrimary,
                            ),
                            backgroundColor: surface,
                            side: BorderSide(
                              color: selected ? AppColors.primary : borderColor,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedType = type),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? EmptyStateView(
                          icon: Icons.filter_list_off_rounded,
                          title: 'No matching history',
                          message:
                              'Try clearing the search query or selecting All.',
                          actionLabel: 'Reset Filters',
                          onAction: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedType = 'all';
                            });
                          },
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: grouped.entries.map((group) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    group.key,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                      color: textMuted,
                                    ),
                                  ),
                                ),
                                ...group.value.map((calc) {
                                  final item = CalculatorItem.findById(
                                    calc.type,
                                  );
                                  final title =
                                      item?.localizedTitle(context) ??
                                      calc.title;
                                  final primaryResult =
                                      calc.results.entries.isNotEmpty
                                      ? calc.results.entries.first
                                      : null;
                                  final summary = primaryResult == null
                                      ? ''
                                      : '${primaryResult.key.replaceAll('_', ' ')}: ${primaryResult.value is num ? (primaryResult.value as num).toStringAsFixed(2) : primaryResult.value}';

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: surface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: borderColor),
                                      ),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 4,
                                            ),
                                        leading: Container(
                                          padding: const EdgeInsets.all(9),
                                          decoration: BoxDecoration(
                                            color:
                                                (item?.iconColor ??
                                                        AppColors.accent)
                                                    .withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Icon(
                                            item?.icon ??
                                                Icons.calculate_rounded,
                                            color:
                                                item?.iconColor ??
                                                AppColors.accent,
                                            size: 20,
                                          ),
                                        ),
                                        title: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: textPrimary,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (summary.isNotEmpty)
                                              Text(
                                                summary,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? AppColors.accentLight
                                                      : AppColors.primary,
                                                ),
                                              ),
                                            Text(
                                              DateFormat(
                                                'h:mm a',
                                              ).format(calc.timestamp),
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (action) {
                                            if (action == 'open' &&
                                                item != null) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: item.builder,
                                                ),
                                              ).then((_) => _loadHistory());
                                            } else if (action == 'share') {
                                              _shareCalculation(calc);
                                            } else if (action == 'delete') {
                                              _deleteItem(calc.id);
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            if (item != null)
                                              const PopupMenuItem(
                                                value: 'open',
                                                child: Text('Open Calculator'),
                                              ),
                                            const PopupMenuItem(
                                              value: 'share',
                                              child: Text('Share'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Delete'),
                                            ),
                                          ],
                                        ),
                                        onTap: item != null
                                            ? () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: item.builder,
                                                  ),
                                                ).then((_) => _loadHistory());
                                              }
                                            : null,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
    );
  }
}
