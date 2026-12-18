import 'package:flutter/material.dart';

import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/calculator_header.dart';

class _FormulaItem {
  final String title;
  final String category;
  final String formula;
  final String explanation;
  final String example;

  const _FormulaItem({
    required this.title,
    required this.category,
    required this.formula,
    required this.explanation,
    required this.example,
  });
}

class FormulaCenterScreen extends StatefulWidget {
  const FormulaCenterScreen({super.key});

  @override
  State<FormulaCenterScreen> createState() => _FormulaCenterScreenState();
}

class _FormulaCenterScreenState extends State<FormulaCenterScreen> {
  String _query = '';

  static const List<_FormulaItem> _formulas = [
    _FormulaItem(
      title: 'Concrete Dry Volume & Mix Ratio',
      category: 'Concrete',
      formula: 'Dry Volume = Wet Volume × 1.54',
      explanation:
          'Loose dry cement, sand, and coarse aggregate contain voids. Multiplying wet compacted volume by 1.54 accounts for bulking and void filling. One 50 kg cement bag = 0.0347 m³.',
      example: 'For 1 m³ of M20 (1:1.5:3): Cement = (1.54 × 1) / 5.5 = 0.28 m³ ≈ 8.1 bags.',
    ),
    _FormulaItem(
      title: 'Mortar & Plaster Dry Volume',
      category: 'Masonry',
      formula: 'Dry Mortar Volume = Wet Volume × 1.33',
      explanation:
          'Mortar for brickwork and plastering uses a 1.33 dry-to-wet factor because fine aggregate voids are smaller than coarse aggregate concrete.',
      example: '1:6 cement mortar for 1 m³ wet volume requires 1.33 m³ dry mix.',
    ),
    _FormulaItem(
      title: 'Steel Rebar Unit Weight',
      category: 'Structural',
      formula: 'Weight (kg/m) = D² / 162',
      explanation:
          'Derived from steel density (7850 kg/m³) × cross-section area (πD²/4). D is the bar diameter in millimeters.',
      example: '12 mm bar: 12² / 162 = 0.889 kg/m (10.67 kg per 12 m bar).',
    ),
    _FormulaItem(
      title: 'Brickwork Quantity Estimation',
      category: 'Masonry',
      formula: 'Bricks = (Wall Volume / Brick Volume with Mortar) × (1 + Wastage)',
      explanation:
          'Standard modular brick (190×90×90 mm) with 10 mm mortar joint becomes 200×100×100 mm = 0.002 m³ (500 bricks per m³). Always add 5–10% wastage.',
      example: '10 m³ brick wall ≈ 5,000 bricks + 5% wastage = 5,250 bricks.',
    ),
    _FormulaItem(
      title: 'Paint Coverage & Coats',
      category: 'Finishing',
      formula: 'Liters = (Net Wall Area × Coats) / Coverage Rate',
      explanation:
          'Subtract door and window openings before dividing by manufacturer coverage (typically 10–12 m²/L per coat on primed walls).',
      example: '100 m² net area, 2 coats at 11 m²/L = 18.2 Liters.',
    ),
    _FormulaItem(
      title: 'Staircase Ergonomics (Blondel Rule)',
      category: 'Structural',
      formula: '2 × Riser + Tread ≈ 600–640 mm',
      explanation:
          'Comfortable residential stairs typically use 150–175 mm risers and 250–300 mm treads. Flight slope should stay between 25° and 40°.',
      example: '3.0 m floor height / 150 mm riser = 20 risers (19 treads).',
    ),
    _FormulaItem(
      title: 'Soil Bulking & Truck Trips',
      category: 'Earthwork',
      formula: 'Loose Volume = Bank Volume × (1 + Swell %)',
      explanation:
          'Excavated soil expands when loosened (clay ~25–30%, sand ~10–15%). Divide loose volume by dumper truck capacity to estimate haulage trips.',
      example: '20 m³ clay pit at 25% swell = 25 m³ loose → 3 trips (10 m³ truck).',
    ),
  ];

  @override
  void initState() {
    super.initState();
    AnalyticsService.logEvent('tool_opened', parameters: {'tool': 'formula_center'});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _formulas.where((f) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return f.title.toLowerCase().contains(q) ||
          f.category.toLowerCase().contains(q) ||
          f.formula.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Engineering Formula Center')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const CalculatorHeader(
                  icon: Icons.menu_book_rounded,
                  iconColor: AppColors.accent,
                  title: 'Formulas & Site Assumptions',
                  description:
                      'Reference equations used across BuildCalc calculators',
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search formulas (e.g., steel, concrete, brick)...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.md),
                ...filtered.map((item) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.category,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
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
                              item.formula,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: isDark ? AppColors.accentLight : AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.explanation,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: isDark ? Colors.white70 : AppColors.textMutedDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Example: ${item.example}',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: isDark ? Colors.white60 : AppColors.textMutedDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                  ),
                  child: const Text(
                    'Disclaimer: BuildCalc provides standard site estimation formulas for planning and budgeting. Certified structural designs must always be approved by a licensed civil/structural engineer.',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SafeArea(top: false, child: AppBannerAd()),
        ],
      ),
    );
  }
}
