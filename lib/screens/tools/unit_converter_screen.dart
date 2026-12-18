import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/calculator_header.dart';

enum ConverterCategory { length, area, volume, weight }

class _UnitDef {
  final String symbol;
  final String name;
  final double toBaseFactor;

  const _UnitDef(this.symbol, this.name, this.toBaseFactor);
}

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController _inputController = TextEditingController(text: '1');
  ConverterCategory _category = ConverterCategory.length;
  int _fromIndex = 0;

  static const Map<ConverterCategory, List<_UnitDef>> _units = {
    ConverterCategory.length: [
      _UnitDef('m', 'Meters', 1.0),
      _UnitDef('ft', 'Feet', 0.3048),
      _UnitDef('in', 'Inches', 0.0254),
      _UnitDef('cm', 'Centimeters', 0.01),
      _UnitDef('mm', 'Millimeters', 0.001),
      _UnitDef('yd', 'Yards', 0.9144),
    ],
    ConverterCategory.area: [
      _UnitDef('sq.m', 'Square Meters', 1.0),
      _UnitDef('sq.ft', 'Square Feet', 0.09290304),
      _UnitDef('sq.yd', 'Square Yards', 0.83612736),
      _UnitDef('acre', 'Acres', 4046.8564224),
      _UnitDef('ha', 'Hectares', 10000.0),
    ],
    ConverterCategory.volume: [
      _UnitDef('m³', 'Cubic Meters', 1.0),
      _UnitDef('ft³', 'Cubic Feet (CFT)', 0.0283168466),
      _UnitDef('L', 'Liters', 0.001),
      _UnitDef('gal', 'US Gallons', 0.0037854118),
      _UnitDef('bag', 'Cement Bags (50kg)', 0.0347),
    ],
    ConverterCategory.weight: [
      _UnitDef('kg', 'Kilograms', 1.0),
      _UnitDef('ton', 'Metric Tonnes', 1000.0),
      _UnitDef('lb', 'Pounds', 0.45359237),
      _UnitDef('g', 'Grams', 0.001),
    ],
  };

  @override
  void initState() {
    super.initState();
    AnalyticsService.logEvent('tool_opened', parameters: {'tool': 'unit_converter'});
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String _categoryLabel(ConverterCategory c) {
    switch (c) {
      case ConverterCategory.length:
        return 'Length';
      case ConverterCategory.area:
        return 'Area';
      case ConverterCategory.volume:
        return 'Volume';
      case ConverterCategory.weight:
        return 'Weight';
    }
  }

  String _formatResult(double val) {
    if (val == 0) return '0';
    if (val.abs() >= 1000) return val.toStringAsFixed(2);
    if (val.abs() >= 1) return val.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return val.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final units = _units[_category]!;
    final safeFromIndex = _fromIndex.clamp(0, units.length - 1);
    final inputValue = double.tryParse(_inputController.text.trim()) ?? 0.0;
    final baseValue = inputValue * units[safeFromIndex].toBaseFactor;

    return Scaffold(
      appBar: AppBar(title: const Text('Engineering Unit Converter')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const CalculatorHeader(
                  icon: Icons.swap_horiz_rounded,
                  iconColor: AppColors.info,
                  title: 'Site & Engineering Converter',
                  description:
                      'Instant offline conversion for metric, imperial & material units',
                ),
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ConverterCategory.values.map((cat) {
                      final selected = _category == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_categoryLabel(cat)),
                          selected: selected,
                          selectedColor: AppColors.accent,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : (isDark ? Colors.white70 : AppColors.primary),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() {
                              _category = cat;
                              _fromIndex = 0;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _inputController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Value',
                          hintText: 'Enter value',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<int>(
                        initialValue: safeFromIndex,
                        decoration: const InputDecoration(labelText: 'From'),
                        items: List.generate(units.length, (i) {
                          return DropdownMenuItem(
                            value: i,
                            child: Text(units[i].symbol),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => _fromIndex = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Converted Values',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(units.length, (i) {
                  final u = units[i];
                  final converted = baseValue / u.toBaseFactor;
                  final formatted = _formatResult(converted);
                  final isSource = i == safeFromIndex;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Clipboard.setData(ClipboardData(text: '$formatted ${u.symbol}'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Copied $formatted ${u.symbol}'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: (isSource ? AppColors.accent : AppColors.primary)
                            .withValues(alpha: 0.14),
                        child: Text(
                          u.symbol,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSource ? AppColors.accent : AppColors.primary,
                          ),
                        ),
                      ),
                      title: Text(
                        u.name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      trailing: Text(
                        '$formatted ${u.symbol}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSource ? AppColors.accent : (isDark ? Colors.white : AppColors.primary),
                        ),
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
