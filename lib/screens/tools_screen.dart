import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_localizations.dart';
import '../models/calculation.dart';
import '../models/calculator_item.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/empty_state.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = CalculatorCategory.all;
  Set<String> _favoriteIds = {};
  List<String> _recentTypeIds = [];

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final favs = await StorageService.getFavoriteCalculatorIds();
    final recent = await StorageService.getRecentCalculations(limit: 8);
    if (!mounted) return;
    final seen = <String>{};
    final recentIds = <String>[];
    for (final Calculation c in recent) {
      if (seen.add(c.type) && CalculatorItem.findById(c.type) != null) {
        recentIds.add(c.type);
      }
    }
    setState(() {
      _favoriteIds = favs;
      _recentTypeIds = recentIds;
    });
  }

  Future<void> _toggleFavorite(String id) async {
    HapticFeedback.selectionClick();
    final isFav = await StorageService.toggleFavoriteCalculator(id);
    if (!mounted) return;
    setState(() {
      if (isFav) {
        _favoriteIds.add(id);
      } else {
        _favoriteIds.remove(id);
      }
    });
  }

  List<CalculatorItem> _filteredCalculators() {
    return CalculatorItem.allCalculators.where((calc) {
      if (_selectedCategory == CalculatorCategory.favorites) {
        if (!_favoriteIds.contains(calc.id)) return false;
      } else if (_selectedCategory != CalculatorCategory.all) {
        if (calc.category != _selectedCategory) return false;
      }
      if (_searchQuery.isNotEmpty &&
          !calc.matchesSearch(_searchQuery, context)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _openTool(CalculatorItem item) {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: item.builder),
    ).then((_) => _loadState());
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

    final filtered = _filteredCalculators();
    final recentTools = _recentTypeIds
        .map(CalculatorItem.findById)
        .whereType<CalculatorItem>()
        .toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tools & Calculators',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${CalculatorItem.allCalculators.length} engineering & estimation tools',
                    style: TextStyle(fontSize: 13, color: textMuted),
                  ),
                ],
              ),
            ),
          ),

          // Search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: AppLocalizations.translate(
                    context,
                    'searchCalculators',
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: textMuted,
                    size: 21,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 19),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              ),
            ),
          ),

          // Category Filter Chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: CalculatorCategory.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = CalculatorCategory.categories[index];
                  final selected = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(
                      CalculatorCategory.localizedCategory(context, cat),
                    ),
                    selected: selected,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedCategory = cat);
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : textPrimary,
                    ),
                    backgroundColor: surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : borderColor,
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),
          ),

          // Recently Used Strip
          if (recentTools.isNotEmpty &&
              _searchQuery.isEmpty &&
              _selectedCategory == CalculatorCategory.all)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 0, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recently Used',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(right: 16),
                        itemCount: recentTools.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final item = recentTools[index];
                          return ActionChip(
                            avatar: Icon(
                              item.icon,
                              size: 16,
                              color: item.iconColor,
                            ),
                            label: Text(item.localizedTitle(context)),
                            backgroundColor: surface,
                            side: BorderSide(color: borderColor),
                            onPressed: () => _openTool(item),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 14)),

          // Grid or Empty
          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: _selectedCategory == CalculatorCategory.favorites
                    ? Icons.star_outline_rounded
                    : Icons.search_off_rounded,
                title: _selectedCategory == CalculatorCategory.favorites
                    ? 'No favorite calculators yet'
                    : 'No matching tools found',
                message: _selectedCategory == CalculatorCategory.favorites
                    ? 'Tap the star icon on any calculator to pin it here for quick access.'
                    : 'Try another keyword or switch to All categories.',
                actionLabel: 'Show All Tools',
                onAction: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _selectedCategory = CalculatorCategory.all;
                  });
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final isFav = _favoriteIds.contains(item.id);
                  return ScaleTap(
                    onTap: () => _openTool(item),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: item.iconColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.iconColor,
                                  size: 22,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                icon: Icon(
                                  isFav
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 20,
                                  color: isFav ? AppColors.accent : textMuted,
                                ),
                                onPressed: () => _toggleFavorite(item.id),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            item.localizedTitle(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.localizedDescription(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.3,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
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
