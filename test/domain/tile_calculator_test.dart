import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/domain/models/calculation_line.dart';
import 'package:ava_ceram/domain/usecases/calculation_summarizer.dart';
import 'package:ava_ceram/domain/usecases/tile_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TileCalculator', () {
    test('uses integer ceiling math for 60 by 120 cm tiles', () {
      final result = _calculate(
        widthCm: 60,
        heightCm: 120,
        requestedHundredths: 100,
        pricePerSquareMeter: 100000,
      );

      expect(result.tileAreaSquareCentimeters, 7200);
      expect(result.tileCount, 2);
      expect(result.suppliedAreaSquareCentimeters, 14400);
      expect(result.linePriceToman, 144000);
    });

    test('preserves exact supplied area for 15 by 15 cm tiles', () {
      final result = _calculate(
        widthCm: 15,
        heightCm: 15,
        requestedHundredths: 100,
        pricePerSquareMeter: 100000,
      );

      expect(result.tileCount, 45);
      expect(result.suppliedAreaSquareCentimeters, 10125);
      expect(result.linePriceToman, 101250);
    });

    test('does not add an extra tile on an exact area boundary', () {
      final result = _calculate(
        widthCm: 100,
        heightCm: 100,
        requestedHundredths: 100,
        pricePerSquareMeter: 80000,
      );

      expect(result.tileCount, 1);
      expect(result.suppliedAreaSquareCentimeters, 10000);
      expect(result.linePriceToman, 80000);
    });

    test('rounds exact half Toman upward using the exact supplied area', () {
      final result = _calculate(
        widthCm: 50,
        heightCm: 100,
        requestedHundredths: 50,
        pricePerSquareMeter: 3,
      );

      expect(result.linePriceToman, 2);
    });

    test('rounds a non-tie to the nearest whole Toman', () {
      final result = _calculate(
        widthCm: 50,
        heightCm: 50,
        requestedHundredths: 25,
        pricePerSquareMeter: 1,
      );

      expect(result.linePriceToman, 0);
    });

    test('sums line prices after each line has been rounded once', () {
      final summary = CalculationSummarizer.summarize([
        _line(price: 1, area: 5000),
        _line(price: 1, area: 5000),
      ]);

      final value = switch (summary) {
        AppSuccess<CalculationSummary>(:final value) => value,
        AppFailure<CalculationSummary>() => throw StateError(
          'Expected valid summary',
        ),
      };
      expect(value.totalPriceToman, 2);
      expect(value.suppliedAreaSquareCentimeters, 10000);
      expect(value.validLineCount, 2);
    });

    test('rejects invalid dimensions, areas, and negative prices', () {
      for (final values in [
        (width: 0, height: 100, area: 100, price: 100),
        (width: 100, height: -1, area: 100, price: 100),
        (width: 100, height: 100, area: 0, price: 100),
        (width: 100, height: 100, area: 100, price: -1),
      ]) {
        final result = TileCalculator.calculate(
          widthCm: values.width,
          heightCm: values.height,
          requestedAreaHundredths: values.area,
          pricePerSquareMeterToman: values.price,
        );
        expect(result, isA<AppFailure<TileCalculation>>());
      }
    });

    test('reports results outside the supported integer model', () {
      final result = TileCalculator.calculate(
        widthCm: 9223372036854775807,
        heightCm: 9223372036854775807,
        requestedAreaHundredths: 100,
        pricePerSquareMeterToman: 1,
      );
      expect(result, isA<AppFailure<TileCalculation>>());
    });
  });
}

CalculationLine _line({required int price, required int area}) {
  return CalculationLine(
    productId: area,
    requestedAreaHundredths: 50,
    tileCount: 1,
    suppliedAreaSquareCentimeters: area,
    linePriceToman: price,
  );
}

TileCalculation _calculate({
  required int widthCm,
  required int heightCm,
  required int requestedHundredths,
  required int pricePerSquareMeter,
}) {
  final result = TileCalculator.calculate(
    widthCm: widthCm,
    heightCm: heightCm,
    requestedAreaHundredths: requestedHundredths,
    pricePerSquareMeterToman: pricePerSquareMeter,
  );
  return switch (result) {
    AppSuccess<TileCalculation>(:final value) => value,
    AppFailure<TileCalculation>() => throw StateError(
      'Expected valid calculation',
    ),
  };
}
