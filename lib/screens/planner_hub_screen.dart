import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/plan/plan_models.dart';
import '../services/plan_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import 'plan/plan_3d_view_screen.dart';
import 'plan/plan_editor_screen.dart';
import 'plan/plan_elevation_screen.dart';
import 'plan/plan_templates_screen.dart';
import 'plan/saved_plans_screen.dart';

class PlannerHubScreen extends StatefulWidget {
  const PlannerHubScreen({super.key});

  @override
  State<PlannerHubScreen> createState() => _PlannerHubScreenState();
}

class _PlannerHubScreenState extends State<PlannerHubScreen> {
  List<FloorPlan> _savedPlans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final plans = await PlanStorageService.getSavedPlans();
    if (!mounted) return;
    setState(() {
      _savedPlans = plans;
      _loading = false;
    });
  }

  void _openEditor([FloorPlan? plan]) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlanEditorScreen(initialPlan: plan)),
    ).then((_) => _loadPlans());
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

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _loadPlans,
        color: AppColors.accent,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            Text(
              'Floor Plan Studio',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Draft 2D blueprints, inspect 3D models & front elevations',
              style: TextStyle(fontSize: 13, color: textMuted),
            ),
            const SizedBox(height: 16),

            // Primary Launch Card
            ScaleTap(
              onTap: () => _openEditor(),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.architecture_rounded,
                        color: AppColors.accentLight,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open 2D CAD Editor',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Create rooms, doors, windows & auto BOQ',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Templates & Saved Plans Row
            Row(
              children: [
                Expanded(
                  child: _PlannerQuickCard(
                    icon: Icons.grid_view_rounded,
                    title: '1-4 BHK Templates',
                    subtitle: 'Ready-made layouts',
                    color: const Color(0xFF0284C7),
                    surface: surface,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PlanTemplatesScreen(),
                        ),
                      ).then((_) => _loadPlans());
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PlannerQuickCard(
                    icon: Icons.folder_copy_outlined,
                    title: 'Saved Plans',
                    subtitle: '${_savedPlans.length} stored locally',
                    color: AppColors.accent,
                    surface: surface,
                    borderColor: borderColor,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavedPlansScreen(),
                        ),
                      ).then((_) => _loadPlans());
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),
            Text(
              'Recent Plans',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_savedPlans.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Icon(Icons.layers_outlined, size: 36, color: textMuted),
                    const SizedBox(height: 10),
                    Text(
                      'No saved floor plans yet',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Start a new blueprint or pick a 1-4 BHK template to customize.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: textMuted),
                    ),
                  ],
                ),
              )
            else
              ..._savedPlans.take(5).map((plan) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${plan.plotWidthFeet.toStringAsFixed(0)} x ${plan.plotLengthFeet.toStringAsFixed(0)} ft • ${plan.rooms.length} rooms',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              onPressed: () => _openEditor(plan),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: const Text('Edit 2D'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => Plan3DViewScreen(plan: plan),
                                ),
                              ),
                              icon: const Icon(
                                Icons.view_in_ar_rounded,
                                size: 16,
                              ),
                              label: const Text('3D View'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PlanElevationScreen(plan: plan),
                                ),
                              ),
                              icon: const Icon(
                                Icons.home_work_outlined,
                                size: 16,
                              ),
                              label: const Text('Elevation'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _PlannerQuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color surface;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _PlannerQuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.surface,
    required this.borderColor,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
