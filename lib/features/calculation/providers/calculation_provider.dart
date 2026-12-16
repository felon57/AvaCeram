import 'package:flutter/foundation.dart';

import '../../../core/errors/app_result.dart';
import '../../../domain/models/calculation_line.dart';
import '../../../domain/models/product.dart';
import '../../../domain/usecases/area_parser.dart';
import '../../../domain/usecases/tile_calculator.dart';

class CalculationProvider extends ChangeNotifier {
  final Map<int, String> _areas = {};

  String areaFor(int productId) => _areas[productId] ?? '';

  void setArea(int productId, String area) {
    _areas[productId] = area;
    notifyListeners();
  }

  AppResult<CalculationLine?> lineFor(Product product) {
    final productId = product.id;
    if (productId == null || areaFor(productId).trim().isEmpty) {
      return const AppSuccess(null);
    }
    final parsedArea = AreaParser.parseHundredths(areaFor(productId));
    late final int areaHundredths;
    switch (parsedArea) {
      case AppFailure<int>(:final error):
        return AppFailure(error);
      case AppSuccess<int>(:final value):
        areaHundredths = value;
    }
    final calculation = TileCalculator.calculate(
      widthCm: product.widthCm,
      heightCm: product.heightCm,
      requestedAreaHundredths: areaHundredths,
      pricePerSquareMeterToman: product.pricePerSquareMeterToman,
    );
    late final TileCalculation calculatedTile;
    switch (calculation) {
      case AppFailure<TileCalculation>(:final error):
        return AppFailure(error);
      case AppSuccess<TileCalculation>(:final value):
        calculatedTile = value;
    }
    return AppSuccess(
      CalculationLine(
        productId: productId,
        requestedAreaHundredths: areaHundredths,
        tileCount: calculatedTile.tileCount,
        suppliedAreaSquareCentimeters:
            calculatedTile.suppliedAreaSquareCentimeters,
        linePriceToman: calculatedTile.linePriceToman,
      ),
    );
  }
}
