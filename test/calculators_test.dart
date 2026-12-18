import 'package:flutter_test/flutter_test.dart';

import 'package:buildcalc/models/calculator_item.dart';
import 'package:buildcalc/models/calculators/excavation_calculation.dart';
import 'package:buildcalc/models/calculators/staircase_calculation.dart';
import 'package:buildcalc/services/calculators/excavation_calculator_service.dart';
import 'package:buildcalc/services/calculators/staircase_calculator_service.dart';

void main() {
  group('StaircaseCalculatorService', () {
    test('calculates valid single-flight staircase accurately', () {
      const input = StaircaseInput(
        totalHeight: 3.0,
        targetRiser: 150,
        targetTread: 300,
        flightWidth: 1.2,
        waistThickness: 150,
        flightCount: 1,
        landingLength: 1.2,
      );

      final result = StaircaseCalculatorService.calculate(input);

      expect(result.isValid, isTrue);
      expect(result.totalRisers, 20);
      expect(result.totalTreads, 19);
      expect(result.actualRiserMm, closeTo(150.0, 0.1));
      expect(result.blondelComfortIndexMm, closeTo(600.0, 0.1));
      expect(result.totalWetVolumeM3, greaterThan(0));
    });

    test('rejects non-positive height', () {
      const input = StaircaseInput(
        totalHeight: 0,
        targetRiser: 150,
        targetTread: 250,
        flightWidth: 1.0,
        waistThickness: 150,
        flightCount: 1,
        landingLength: 1.0,
      );

      final result = StaircaseCalculatorService.calculate(input);
      expect(result.isValid, isFalse);
      expect(result.errorMessage, isNotNull);
    });
  });

  group('ExcavationCalculatorService', () {
    test('computes pit volume, swell and safety warning for deep trench', () {
      const input = ExcavationInput(
        type: ExcavationType.trench,
        length: 4.0,
        width: 2.0,
        depth: 2.0,
        quantity: 1,
        workingSpace: 0.0,
        bulkingFactorPercent: 25.0,
        compactionFactorPercent: 10.0,
        structureVolumeM3: 4.0,
        truckCapacityM3: 10.0,
      );

      final result = ExcavationCalculatorService.calculate(input);

      expect(result.isValid, isTrue);
      expect(result.inSituExcavationM3, closeTo(16.0, 0.001));
      expect(result.looseSoilM3, closeTo(20.0, 0.001));
      expect(result.warnings, isNotEmpty);
    });

    test('rejects invalid zero truck capacity', () {
      const input = ExcavationInput(
        type: ExcavationType.isolatedFooting,
        length: 2.0,
        width: 2.0,
        depth: 1.0,
        quantity: 1,
        workingSpace: 0.0,
        bulkingFactorPercent: 20.0,
        compactionFactorPercent: 10.0,
        structureVolumeM3: 0.0,
        truckCapacityM3: 0.0,
      );

      final result = ExcavationCalculatorService.calculate(input);
      expect(result.isValid, isFalse);
    });
  });

  group('CalculatorItem registry', () {
    test('all calculator IDs are unique and searchable', () {
      final items = CalculatorItem.allCalculators;
      final ids = items.map((e) => e.id).toSet();

      expect(ids.length, items.length);
      expect(items.length, greaterThanOrEqualTo(14));
      expect(
        items.any((e) => e.id == 'unit_converter' && e.matchesSearch('feet')),
        isTrue,
      );
    });
  });

  group('Core civil engineering reference formulas', () {
    test('cement 1:6 mortar dry volume 1.54 and 50kg bag volume 0.0347 m3', () {
      const wetVolume = 1.0;
      const dryVolume = wetVolume * 1.54;
      final cementBags = ((dryVolume * 1) / 7) / 0.0347;
      expect(cementBags, closeTo(6.34, 0.05));
    });

    test('steel rebar weight D^2 / 162 for 12mm bar', () {
      const d = 12.0;
      const kgPerMeter = (d * d) / 162.0;
      expect(kgPerMeter, closeTo(0.8889, 0.001));
    });
  });
}
