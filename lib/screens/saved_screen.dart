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

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Calculation> _saved = [];
  String _searchQuery = '';
  String _selectedType = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final saved = await StorageService.getSavedCalculations();
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _isLoading = false;
    });
  }

  Future<void> _removeSaved(String id) async {
    HapticFeedback.lightImpact();
    await StorageService.removeSavedCalculation(id);
    await _loadSaved();
  }

  void _shareCalculation(Calculation calc) {
    final item = CalculatorItem.findById(calc.type);
    final title = item?.localizedTitle(context) ?? calc.title;
    final buffer = StringBuffer('BuildCalc Saved - $title\n');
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

  void _showCalculationDetails(Calculation calc) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.textLight : AppColors.textDark;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;
    final item = CalculatorItem.findById(calc.type);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (item?.iconColor ?? AppColors.accent).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item?.icon ?? Icons.bookmark_rounded,
                        color: item?.iconColor ?? AppColors.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item?.localizedTitle(context) ?? calc.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            DateFormat(
                              'MMM d, yyyy • h:mm a',
                            ).format(calc.timestamp),
                            style: TextStyle(fontSize: 12, color: textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_outlined),
                      onPressed: () => _shareCalculation(calc),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(
                  'INPUTS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                ...calc.inputs.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key.replaceAll('_', ' '),
                          style: TextStyle(fontSize: 13.5, color: textMuted),
                        ),
                        Text(
                          e.value.toString(),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 24),
                Text(
                  'RESULTS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                ...calc.results.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key.replaceAll('_', ' '),
                          style: TextStyle(fontSize: 13.5, color: textMuted),
                        ),
                        Text(
                          e.value is num
                              ? (e.value as num).toStringAsFixed(2)
                              : e.value.toString(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _removeSaved(calc.id);
                        },
                        child: const Text('Remove'),
                      ),
                    ),
                    if (item != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: item.builder),
                            );
                          },
                          child: const Text('Open Calculator'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

    final availableTypes = <String>{'all', ..._saved.map((e) => e.type)};

    final filtered = _saved.where((calc) {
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

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.translate(context, 'saved'))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _saved.isEmpty
          ? EmptyStateView(
              icon: Icons.bookmark_border_rounded,
              title: 'Save your important calculations',
              message:
                  'Tap the bookmark icon on any calculator result card to pin key quantities and cost estimates here for quick reference on site.',
              actionLabel: 'Browse Calculators',
              actionIcon: Icons.calculate_rounded,
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(body: ToolsScreen()),
                  ),
                ).then((_) => _loadSaved());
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
                      hintText: 'Search saved calculations...',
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
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final calc = filtered[index];
                      final item = CalculatorItem.findById(calc.type);
                      final primaryResult = calc.results.entries.isNotEmpty
                          ? calc.results.entries.first
                          : null;
                      final summary = primaryResult == null
                          ? ''
                          : '${primaryResult.key.replaceAll('_', ' ')}: ${primaryResult.value is num ? (primaryResult.value as num).toStringAsFixed(2) : primaryResult.value}';

                      return Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: (item?.iconColor ?? AppColors.accent)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item?.icon ?? Icons.bookmark_rounded,
                              color: item?.iconColor ?? AppColors.accent,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            item?.localizedTitle(context) ?? calc.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                  'MMM d, yyyy • h:mm a',
                                ).format(calc.timestamp),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Share',
                                icon: const Icon(
                                  Icons.share_outlined,
                                  size: 20,
                                ),
                                onPressed: () => _shareCalculation(calc),
                              ),
                              IconButton(
                                tooltip: 'Remove bookmark',
                                icon: const Icon(
                                  Icons.bookmark_remove_outlined,
                                  size: 20,
                                ),
                                onPressed: () => _removeSaved(calc.id),
                              ),
                            ],
                          ),
                          onTap: () => _showCalculationDetails(calc),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
