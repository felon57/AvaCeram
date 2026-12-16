import '../../core/errors/app_result.dart';

class TileCalculation {
  const TileCalculation({
    required this.tileAreaSquareCentimeters,
    required this.tileCount,
    required this.suppliedAreaSquareCentimeters,
    required this.linePriceToman,
  });

  final int tileAreaSquareCentimeters;
  final int tileCount;
  final int suppliedAreaSquareCentimeters;
  final int linePriceToman;
}

abstract final class TileCalculator {
  static AppResult<TileCalculation> calculate({
    required int widthCm,
    required int heightCm,
    required int requestedAreaHundredths,
    required int pricePerSquareMeterToman,
  }) {
    if (widthCm <= 0 || heightCm <= 0) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'product.dimensions_must_be_positive',
        ),
      );
    }
    if (requestedAreaHundredths <= 0) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'area.must_be_positive',
        ),
      );
    }
    if (pricePerSquareMeterToman < 0) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'product.price_must_not_be_negative',
        ),
      );
    }

    final tileArea = BigInt.from(widthCm) * BigInt.from(heightCm);
    final requestedArea =
        BigInt.from(requestedAreaHundredths) * BigInt.from(100);
    final tileCount =
        requestedArea ~/ tileArea +
        (requestedArea.remainder(tileArea) == BigInt.zero
            ? BigInt.zero
            : BigInt.one);
    final suppliedArea = tileCount * tileArea;
    final priceNumerator = suppliedArea * BigInt.from(pricePerSquareMeterToman);
    const squareCentimetersPerSquareMeter = 10000;
    final priceDenominator = BigInt.from(squareCentimetersPerSquareMeter);
    final priceQuotient = priceNumerator ~/ priceDenominator;
    final priceRemainder = priceNumerator.remainder(priceDenominator);
    final roundedPrice =
        priceQuotient +
        (priceRemainder * BigInt.two >= priceDenominator
            ? BigInt.one
            : BigInt.zero);

    final values = [tileArea, tileCount, suppliedArea, roundedPrice];
    if (values.any((value) => value > _maxSafeInt)) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.overflow,
          messageKey: 'calculation.value_out_of_range',
        ),
      );
    }

    return AppSuccess(
      TileCalculation(
        tileAreaSquareCentimeters: tileArea.toInt(),
        tileCount: tileCount.toInt(),
        suppliedAreaSquareCentimeters: suppliedArea.toInt(),
        linePriceToman: roundedPrice.toInt(),
      ),
    );
  }

  static final _maxSafeInt = BigInt.parse('9223372036854775807');
}
