import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../app_localizations.dart';
import '../models/calculation.dart';
import '../models/calculator_item.dart';
import '../models/project.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/buildcalc_logo.dart';
import 'calculators/cost_estimator.dart';
import 'history_screen.dart';
import 'plan/plan_editor_screen.dart';
import 'tools/formula_center_screen.dart';
import 'tools/material_prices_screen.dart';
import 'tools/unit_converter_screen.dart';

class HomeDashboardTab extends StatefulWidget {
  final VoidCallback onOpenTools;
  final VoidCallback onOpenPlanner;
  final VoidCallback onOpenProjects;
  final VoidCallback onOpenSettings;

  const HomeDashboardTab({
    super.key,
    required this.onOpenTools,
    required this.onOpenPlanner,
    required this.onOpenProjects,
    required this.onOpenSettings,
  });

  @override
  State<HomeDashboardTab> createState() => _HomeDashboardTabState();
}

class _HomeDashboardTabState extends State<HomeDashboardTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Calculation> _recentCalculations = [];
  List<Project> _projects = [];

  static const List<String> _quickToolIds = [
    'cement',
    'brick',
    'steel',
    'sand',
    'tile',
    'paint',
  ];

  static const List<String> _dailyTips = [
    'Dry volume of concrete is 1.54x wet volume to account for aggregate voids.',
    'Subtract door and window openings before ordering bricks, paint, or plaster.',
    'Steel rebar unit weight (kg/m) = D^2 / 162, where D is bar diameter in mm.',
    'Add 5-10% wastage allowance for tile and brick cutting losses on site.',
    'For comfortable stairs, keep 2 x Riser + Tread between 600 mm and 640 mm.',
    'Cure concrete slabs for at least 7-14 days to achieve target compressive strength.',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final recent = await StorageService.getRecentCalculations(limit: 3);
    final projects = await StorageService.getProjects();
    if (!mounted) return;
    setState(() {
      _recentCalculations = recent;
      _projects = projects;
    });
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _dailyTipText() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return _dailyTips[dayOfYear % _dailyTips.length];
  }

  void _openCalculator(CalculatorItem item) {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: item.builder),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.textLight : AppColors.textDark;
    final textMuted = isDark
        ? AppColors.textMutedLight
        : AppColors.textMutedDark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final query = _searchQuery.trim().toLowerCase();
    final isSearching = query.isNotEmpty;
    final matchingTools = isSearching
        ? CalculatorItem.allCalculators
              .where((c) => c.matchesSearch(query, context))
              .toList()
        : const <CalculatorItem>[];
    final matchingProjects = isSearching
        ? _projects
              .where(
                (p) =>
                    p.name.toLowerCase().contains(query) ||
                    p.location.toLowerCase().contains(query),
              )
              .toList()
        : const <Project>[];

    final quickTools = _quickToolIds
        .map(CalculatorItem.findById)
        .whereType<CalculatorItem>()
        .toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.accent,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // A. Compact Top App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                child: Row(
                  children: [
                    BuildCalcLogo(size: 38, darkSurface: isDark),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greetingText(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: textMuted,
                            ),
                          ),
                          Text(
                            'BuildCalc',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : AppColors.primary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: AppLocalizations.translate(context, 'history'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HistoryScreen(),
                          ),
                        ).then((_) => _loadData());
                      },
                      icon: Icon(Icons.history_rounded, color: textPrimary),
                    ),
                    IconButton(
                      tooltip: AppLocalizations.translate(context, 'settings'),
                      onPressed: widget.onOpenSettings,
                      icon: Icon(Icons.settings_outlined, color: textPrimary),
                    ),
                  ],
                ),
              ),
            ),

            // B. Prominent Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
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
                    suffixIcon: isSearching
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

            if (isSearching) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Search results (${matchingTools.length + matchingProjects.length})',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textMuted,
                    ),
                  ),
                ),
              ),
              if (matchingTools.isEmpty && matchingProjects.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No tools or projects match "$_searchQuery".',
                        style: TextStyle(color: textMuted),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: matchingTools.length + matchingProjects.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (index < matchingTools.length) {
                        final tool = matchingTools[index];
                        return ListTile(
                          tileColor: surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: borderColor),
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tool.iconColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(tool.icon, color: tool.iconColor),
                          ),
                          title: Text(
                            tool.localizedTitle(context),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            tool.localizedDescription(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openCalculator(tool),
                        );
                      }
                      final project =
                          matchingProjects[index - matchingTools.length];
                      return ListTile(
                        tileColor: surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: borderColor),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.folder_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          project.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          project.location.isEmpty
                              ? project.statusLabel
                              : '${project.location} • ${project.statusLabel}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: widget.onOpenProjects,
                      );
                    },
                  ),
                ),
            ] else ...[
              // C. Featured Workspace
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Workspace',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _FeaturedWorkspaceTile(
                                title: 'Floor Plan\nStudio',
                                subtitle: '2D CAD & 3D',
                                icon: Icons.architecture_rounded,
                                color: AppColors.primary,
                                isPrimary: true,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const PlanEditorScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _FeaturedWorkspaceTile(
                                title: 'Cost\nEstimator',
                                subtitle: 'Budget & BOQ',
                                icon: Icons.calculate_rounded,
                                color: AppColors.accent,
                                isPrimary: false,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CostEstimator(),
                                    ),
                                  ).then((_) => _loadData());
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // D. Quick Tools (6 essential calculators)
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 1,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Quick Calculators',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onOpenTools,
                              child: const Text('View all'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: quickTools.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: 0.94,
                              ),
                          itemBuilder: (context, index) {
                            final item = quickTools[index];
                            return ScaleTap(
                              onTap: () => _openCalculator(item),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: item.iconColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        color: item.iconColor,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.localizedTitle(context),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.2,
                                        fontWeight: FontWeight.w600,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // E. Project Overview & Recent Activity
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Continue Working',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onOpenProjects,
                              child: const Text('Projects'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (_projects.isNotEmpty)
                          _ActiveProjectSummary(
                            project: _projects.first,
                            surface: surface,
                            borderColor: borderColor,
                            textPrimary: textPrimary,
                            textMuted: textMuted,
                            onTap: widget.onOpenProjects,
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.folder_open_rounded,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Track a site project',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Organize budgets, expenses, and site notes.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: widget.onOpenProjects,
                                  child: const Text('Create'),
                                ),
                              ],
                            ),
                          ),
                        if (_recentCalculations.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ..._recentCalculations.take(2).map((calc) {
                            final item = CalculatorItem.findById(calc.type);
                            final firstResult = calc.results.entries.isNotEmpty
                                ? calc.results.entries.first
                                : null;
                            final valueText = firstResult == null
                                ? ''
                                : (firstResult.value is num
                                      ? (firstResult.value as num)
                                            .toStringAsFixed(1)
                                      : firstResult.value.toString());

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  if (item != null) _openCalculator(item);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item?.icon ?? Icons.calculate_rounded,
                                        color:
                                            item?.iconColor ?? AppColors.accent,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item?.localizedTitle(context) ??
                                                  calc.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: textPrimary,
                                              ),
                                            ),
                                            Text(
                                              DateFormat(
                                                'MMM d • h:mm a',
                                              ).format(calc.timestamp),
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (valueText.isNotEmpty)
                                        Text(
                                          valueText,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.accentLight
                                                : AppColors.primary,
                                          ),
                                        ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // F. Discover More & Daily Engineering Tip
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Discover More',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _DiscoverChip(
                                icon: Icons.swap_horiz_rounded,
                                label: 'Unit Converter',
                                surface: surface,
                                borderColor: borderColor,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const UnitConverterScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DiscoverChip(
                                icon: Icons.sell_outlined,
                                label: 'Material Prices',
                                surface: surface,
                                borderColor: borderColor,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const MaterialPricesScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DiscoverChip(
                                icon: Icons.menu_book_rounded,
                                label: 'Formulas',
                                surface: surface,
                                borderColor: borderColor,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const FormulaCenterScreen(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.lightbulb_outline_rounded,
                                color: AppColors.accent,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily Engineering Tip',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.accentLight
                                            : AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      _dailyTipText(),
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeaturedWorkspaceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isPrimary;
  final VoidCallback onTap;

  const _FeaturedWorkspaceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isPrimary
        ? AppColors.primary
        : (isDark ? AppColors.darkSurface : Colors.white);
    final fg = isPrimary
        ? Colors.white
        : (isDark ? AppColors.textLight : AppColors.textDark);
    final subColor = isPrimary
        ? Colors.white70
        : (isDark ? AppColors.textMutedLight : AppColors.textMutedDark);

    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: isPrimary
              ? null
              : Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.14)
                    : color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isPrimary ? AppColors.accentLight : color,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: fg,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: subColor),
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, size: 15, color: subColor),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveProjectSummary extends StatelessWidget {
  final Project project;
  final Color surface;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _ActiveProjectSummary({
    required this.project,
    required this.surface,
    required this.borderColor,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final spent = project.totalMaterialCost;
    final budget = project.budget;
    final ratio = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final isOver = budget > 0 && spent > budget;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    project.statusLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: borderColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOver ? AppColors.error : AppColors.success,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Spent ${spent.toStringAsFixed(0)} of ${budget.toStringAsFixed(0)} budget',
              style: TextStyle(fontSize: 12, color: textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color surface;
  final Color borderColor;
  final VoidCallback onTap;

  const _DiscoverChip({
    required this.icon,
    required this.label,
    required this.surface,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.accentLight : AppColors.primary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textLight : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
