import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Collapsible card explaining the engineering formula and site assumptions
/// used by a calculator, clearly distinguishing estimates from certified designs.
class FormulaInfoCard extends StatelessWidget {
  final String title;
  final String formula;
  final List<String> assumptions;

  const FormulaInfoCard({
    super.key,
    this.title = 'Formula & Site Assumptions',
    required this.formula,
    required this.assumptions,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.functions_rounded,
            size: 18,
            color: AppColors.info,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              formula,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.accentLight : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...assumptions.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      a,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: isDark ? Colors.white70 : AppColors.textMutedDark,
                      ),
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
