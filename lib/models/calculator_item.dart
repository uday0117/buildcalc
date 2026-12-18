import 'package:flutter/material.dart';

import '../app_localizations.dart';
import '../screens/calculators/area_calculator.dart';
import '../screens/calculators/brick_calculator.dart';
import '../screens/calculators/cement_calculator.dart';
import '../screens/calculators/concrete_mix_calculator.dart';
import '../screens/calculators/cost_estimator.dart';
import '../screens/calculators/excavation_calculator.dart';
import '../screens/calculators/paint_calculator.dart';
import '../screens/calculators/sand_calculator.dart';
import '../screens/calculators/staircase_calculator.dart';
import '../screens/calculators/steel_calculator.dart';
import '../screens/calculators/tile_calculator.dart';
import '../screens/calculators/water_tank_calculator.dart';
import '../screens/quotations/quotations_list_screen.dart';
import '../screens/tools/formula_center_screen.dart';
import '../screens/tools/material_prices_screen.dart';
import '../screens/tools/site_report_screen.dart';
import '../screens/tools/unit_converter_screen.dart';
import '../screens/vastu/vastu_checker_screen.dart';

class CalculatorCategory {
  static const String all = 'All';
  static const String favorites = 'Favorites';
  static const String masonry = 'Masonry & Concrete';
  static const String finishing = 'Finishing & Surfaces';
  static const String structural = 'Structural & Sizing';
  static const String estimation = 'Estimation & Cost';

  static const List<String> categories = [
    all,
    favorites,
    masonry,
    finishing,
    structural,
    estimation,
  ];

  static String localizedCategory(BuildContext context, String category) {
    switch (category) {
      case all:
        return AppLocalizations.translate(context, 'all');
      case favorites:
        return AppLocalizations.translate(context, 'favorites');
      case masonry:
        return AppLocalizations.translate(context, 'masonryAndConcrete');
      case finishing:
        return AppLocalizations.translate(context, 'finishingAndSurfaces');
      case structural:
        return AppLocalizations.translate(context, 'structuralAndSizing');
      case estimation:
        return AppLocalizations.translate(context, 'estimationAndCost');
      default:
        return category;
    }
  }
}

class CalculatorItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final IconData icon;
  final Color iconColor;
  final List<String> keywords;
  final WidgetBuilder builder;

  const CalculatorItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.keywords,
    required this.builder,
  });

  String localizedTitle(BuildContext context) {
    final trans = AppLocalizations.translate(context, id);
    return trans != id ? trans : title;
  }

  String localizedDescription(BuildContext context) {
    final trans = AppLocalizations.translate(context, '${id}Desc');
    return trans != '${id}Desc' ? trans : description;
  }

  bool matchesSearch(String query, [BuildContext? context]) {
    if (query.trim().isEmpty) return true;
    final clean = query.trim().toLowerCase();
    if (title.toLowerCase().contains(clean)) return true;
    if (category.toLowerCase().contains(clean)) return true;
    if (description.toLowerCase().contains(clean)) return true;
    if (context != null) {
      final locTitle = localizedTitle(context).toLowerCase();
      if (locTitle.contains(clean)) return true;
      final locDesc = localizedDescription(context).toLowerCase();
      if (locDesc.contains(clean)) return true;
      final locCat =
          CalculatorCategory.localizedCategory(context, category).toLowerCase();
      if (locCat.contains(clean)) return true;
    }
    for (final kw in keywords) {
      if (kw.toLowerCase().contains(clean)) return true;
    }
    return false;
  }

  static List<CalculatorItem> get allCalculators => [
    CalculatorItem(
      id: 'cement',
      title: 'Cement Calculator',
      category: CalculatorCategory.masonry,
      description: 'Cement bags and sand volume for concrete & mortar',
      icon: Icons.architecture_rounded,
      iconColor: const Color(0xFF795548),
      keywords: ['cement', 'concrete', 'mortar', 'bags', 'slab', 'mix', 'sand'],
      builder: (context) => const CementCalculator(),
    ),
    CalculatorItem(
      id: 'brick',
      title: 'Brick Calculator',
      category: CalculatorCategory.masonry,
      description: 'Brick count with wall thickness and wastage',
      icon: Icons.grid_4x4_rounded,
      iconColor: const Color(0xFFD32F2F),
      keywords: ['brick', 'bricks', 'wall', 'masonry', 'blocks', 'thickness'],
      builder: (context) => const BrickCalculator(),
    ),
    CalculatorItem(
      id: 'sand',
      title: 'Sand Calculator',
      category: CalculatorCategory.masonry,
      description: 'Sand volume in cubic meters, cubic feet & tonnes',
      icon: Icons.terrain_rounded,
      iconColor: const Color(0xFFFFA726),
      keywords: [
        'sand',
        'aggregate',
        'tonnes',
        'cubic feet',
        'plaster',
        'filling',
      ],
      builder: (context) => const SandCalculator(),
    ),
    CalculatorItem(
      id: 'paint',
      title: 'Paint Calculator',
      category: CalculatorCategory.finishing,
      description: 'Liters of paint required by wall area & coats',
      icon: Icons.format_paint_rounded,
      iconColor: const Color(0xFF42A5F5),
      keywords: [
        'paint',
        'primer',
        'coats',
        'wall',
        'coverage',
        'room',
        'color',
      ],
      builder: (context) => const PaintCalculator(),
    ),
    CalculatorItem(
      id: 'tile',
      title: 'Tile Calculator',
      category: CalculatorCategory.finishing,
      description: 'Flooring tile counts and boxes with 10% wastage',
      icon: Icons.dashboard_rounded,
      iconColor: const Color(0xFF8D6E63),
      keywords: [
        'tile',
        'tiles',
        'floor',
        'flooring',
        'boxes',
        'ceramic',
        'porcelain',
      ],
      builder: (context) => const TileCalculator(),
    ),
    CalculatorItem(
      id: 'steel',
      title: 'Steel Calculator',
      category: CalculatorCategory.structural,
      description: 'Rebar weight per bar and total steel in kg & tonnes',
      icon: Icons.fence_rounded,
      iconColor: const Color(0xFF607D8B),
      keywords: [
        'steel',
        'rebar',
        'iron',
        'rod',
        'reinforcement',
        'diameter',
        'weight',
      ],
      builder: (context) => const SteelCalculator(),
    ),
    CalculatorItem(
      id: 'area',
      title: 'Area Calculator',
      category: CalculatorCategory.structural,
      description:
          'Area and perimeter for rectangle, square, circle & triangle',
      icon: Icons.square_foot_rounded,
      iconColor: const Color(0xFF66BB6A),
      keywords: [
        'area',
        'perimeter',
        'square',
        'rectangle',
        'circle',
        'triangle',
        'dimensions',
      ],
      builder: (context) => const AreaCalculator(),
    ),
    CalculatorItem(
      id: 'cost_estimator',
      title: 'Cost Estimator',
      category: CalculatorCategory.estimation,
      description: 'Construction budget estimation by area & quality tier',
      icon: Icons.calculate_rounded,
      iconColor: const Color(0xFFFF9800),
      keywords: [
        'cost',
        'budget',
        'estimator',
        'rate',
        'price',
        'total',
        'construction',
      ],
      builder: (context) => const CostEstimator(),
    ),
    CalculatorItem(
      id: 'staircase',
      title: 'Staircase Calculator',
      category: CalculatorCategory.structural,
      description: 'Riser, tread, waist slab, flight angle & concrete volume',
      icon: Icons.stairs_rounded,
      iconColor: const Color(0xFFFF8C00),
      keywords: [
        'stair',
        'stairs',
        'staircase',
        'riser',
        'tread',
        'flight',
        'landing',
        'steps',
        'waist',
      ],
      builder: (context) => const StaircaseCalculator(),
    ),
    CalculatorItem(
      id: 'excavation',
      title: 'Excavation & Backfilling',
      category: CalculatorCategory.masonry,
      description: 'Earthwork volume, soil bulking, backfill & truck trips',
      icon: Icons.agriculture_rounded,
      iconColor: const Color(0xFF8D6E63),
      keywords: [
        'excavation',
        'earthwork',
        'trench',
        'backfill',
        'soil',
        'foundation',
        'pit',
        'truck',
        'dumper',
      ],
      builder: (context) => const ExcavationCalculator(),
    ),
    CalculatorItem(
      id: 'concrete_mix',
      title: 'Concrete Mix Design',
      category: CalculatorCategory.masonry,
      description: 'M10-M30 mix ratios, cement bags, sand, aggregate & water',
      icon: Icons.foundation_rounded,
      iconColor: const Color(0xFF455A64),
      keywords: [
        'concrete',
        'mix',
        'm20',
        'm25',
        'm15',
        'slab',
        'beam',
        'column',
        'grade',
        'rcc',
      ],
      builder: (context) => const ConcreteMixCalculator(),
    ),
    CalculatorItem(
      id: 'water_tank',
      title: 'Water Tank & Sump',
      category: CalculatorCategory.structural,
      description: 'Tank capacity in Liters & Gallons, brickwork & plaster area',
      icon: Icons.water_drop_rounded,
      iconColor: const Color(0xFF0288D1),
      keywords: [
        'water',
        'tank',
        'sump',
        'capacity',
        'liters',
        'gallons',
        'storage',
        'plumbing',
      ],
      builder: (context) => const WaterTankCalculator(),
    ),
    CalculatorItem(
      id: 'quotation_maker',
      title: 'Contractor Quotation & Invoicing',
      category: CalculatorCategory.estimation,
      description: 'Professional client PDF quotes with WhatsApp share & branding',
      icon: Icons.receipt_long_rounded,
      iconColor: const Color(0xFFFF8C00),
      keywords: [
        'quote',
        'quotation',
        'invoice',
        'estimate',
        'client',
        'pdf',
        'whatsapp',
        'bill',
        'contractor',
      ],
      builder: (context) => const QuotationsListScreen(),
    ),
    CalculatorItem(
      id: 'vastu_checker',
      title: 'Vastu Shastra & Room Checker',
      category: CalculatorCategory.structural,
      description: 'Interactive Vedic compass, house plan auditor & compliance score',
      icon: Icons.explore_rounded,
      iconColor: const Color(0xFFD97706),
      keywords: [
        'vastu',
        'compass',
        'shastra',
        'vedic',
        'direction',
        'orientation',
        'room',
        'kitchen',
        'pooja',
        'puja',
        'ishanya',
        'mandala',
        'house plan',
      ],
      builder: (context) => const VastuCheckerScreen(),
    ),
    CalculatorItem(
      id: 'unit_converter',
      title: 'Unit Converter',
      category: CalculatorCategory.structural,
      description: 'Convert meters, feet, sq.ft, m³, CFT, liters, gallons & kg',
      icon: Icons.swap_horiz_rounded,
      iconColor: const Color(0xFF3B82F6),
      keywords: [
        'convert',
        'converter',
        'unit',
        'feet',
        'meter',
        'sqft',
        'cft',
        'gallon',
        'ton',
      ],
      builder: (context) => const UnitConverterScreen(),
    ),
    CalculatorItem(
      id: 'material_prices',
      title: 'Material Price Calculator',
      category: CalculatorCategory.estimation,
      description: 'Configure local market rates & compute total material cost',
      icon: Icons.price_change_rounded,
      iconColor: const Color(0xFF10B981),
      keywords: ['price', 'rate', 'market', 'cost', 'cement', 'brick', 'steel'],
      builder: (context) => const MaterialPricesScreen(),
    ),
    CalculatorItem(
      id: 'formula_center',
      title: 'Formula & Knowledge Center',
      category: CalculatorCategory.structural,
      description: 'Reference civil engineering formulas, mix ratios & assumptions',
      icon: Icons.menu_book_rounded,
      iconColor: const Color(0xFFFF8C00),
      keywords: ['formula', 'guide', 'reference', 'ratio', 'm20', 'd2/162', '1.54'],
      builder: (context) => const FormulaCenterScreen(),
    ),
    CalculatorItem(
      id: 'site_report',
      title: 'Daily Site Report',
      category: CalculatorCategory.estimation,
      description: 'Log daily weather, workforce, progress & share site reports',
      icon: Icons.assignment_rounded,
      iconColor: const Color(0xFF1E3A5F),
      keywords: ['site', 'report', 'daily', 'log', 'progress', 'workers', 'weather'],
      builder: (context) => const SiteReportScreen(),
    ),
  ];

  static CalculatorItem? findById(String id) {
    try {
      return allCalculators.firstWhere((calc) => calc.id == id);
    } catch (_) {
      return null;
    }
  }
}
