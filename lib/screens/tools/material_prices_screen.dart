import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/analytics_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ad_banner.dart';
import '../../widgets/calculator_header.dart';

class MaterialPricesScreen extends StatefulWidget {
  const MaterialPricesScreen({super.key});

  @override
  State<MaterialPricesScreen> createState() => _MaterialPricesScreenState();
}

class _MaterialPricesScreenState extends State<MaterialPricesScreen> {
  static const String _prefsKey = 'local_material_prices_v1';

  static const Map<String, double> _defaults = {
    'Cement (per 50 kg bag)': 420.0,
    'Bricks (per piece)': 9.0,
    'Sand (per CFT)': 55.0,
    'Aggregate (per CFT)': 48.0,
    'Steel Rebar (per kg)': 72.0,
    'Paint (per liter)': 320.0,
    'Floor Tiles (per sq.ft)': 65.0,
  };

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, TextEditingController> _qtyControllers = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logEvent('tool_opened', parameters: {'tool': 'material_prices'});
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    Map<String, dynamic> saved = {};
    if (raw != null) {
      try {
        saved = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }

    for (final entry in _defaults.entries) {
      final rate = (saved[entry.key] as num?)?.toDouble() ?? entry.value;
      _controllers[entry.key] = TextEditingController(text: rate.toStringAsFixed(0));
      _qtyControllers[entry.key] = TextEditingController(text: '0');
    }

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _savePrices() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, double>{};
    for (final entry in _controllers.entries) {
      data[entry.key] = double.tryParse(entry.value.text) ?? _defaults[entry.key]!;
    }
    await prefs.setString(_prefsKey, jsonEncode(data));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local material rates saved offline')),
    );
  }

  Future<void> _resetDefaults() async {
    for (final entry in _defaults.entries) {
      _controllers[entry.key]?.text = entry.value.toStringAsFixed(0);
      _qtyControllers[entry.key]?.text = '0';
    }
    await _savePrices();
    if (mounted) setState(() {});
  }

  double _computeGrandTotal() {
    double total = 0;
    for (final key in _defaults.keys) {
      final rate = double.tryParse(_controllers[key]?.text ?? '') ?? 0;
      final qty = double.tryParse(_qtyControllers[key]?.text ?? '') ?? 0;
      total += rate * qty;
    }
    return total;
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final grandTotal = _loading ? 0.0 : _computeGrandTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Material Price Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            tooltip: 'Reset defaults',
            onPressed: _resetDefaults,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      const CalculatorHeader(
                        icon: Icons.price_change_rounded,
                        iconColor: AppColors.success,
                        title: 'Local Material Rates',
                        description:
                            'Configure your local market rates and estimate total cost',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? AppColors.darkPrimaryGradient
                              : AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(AppTheme.radiusL),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimated Material Total',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              grandTotal.toStringAsFixed(2),
                              style: const TextStyle(
                                color: AppColors.accentLight,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ..._defaults.keys.map((name) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controllers[name],
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Unit Price',
                                          isDense: true,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        controller: _qtyControllers[name],
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Quantity',
                                          isDense: true,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _savePrices,
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save Local Rates'),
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
