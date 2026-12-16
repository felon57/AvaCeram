import '../../core/errors/app_result.dart';
import '../models/calculation_line.dart';

abstract final class CalculationSummarizer {
  static AppResult<CalculationSummary> summarize(
    Iterable<CalculationLine> validLines,
  ) {
    var area = BigInt.zero;
    var price = BigInt.zero;
    var count = 0;
    for (final line in validLines) {
      if (line.requestedAreaHundredths <= 0 ||
          line.tileCount <= 0 ||
          line.suppliedAreaSquareCentimeters <= 0 ||
          line.linePriceToman < 0) {
        return const AppFailure(
          AppError(
            code: AppErrorCode.validation,
            messageKey: 'calculation.invalid_line',
          ),
        );
      }
      area += BigInt.from(line.suppliedAreaSquareCentimeters);
      price += BigInt.from(line.linePriceToman);
      count++;
    }

    if (area > _maxSafeInt || price > _maxSafeInt) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.overflow,
          messageKey: 'calculation.total_out_of_range',
        ),
      );
    }
    return AppSuccess(
      CalculationSummary(
        suppliedAreaSquareCentimeters: area.toInt(),
        totalPriceToman: price.toInt(),
        validLineCount: count,
      ),
    );
  }

  static final _maxSafeInt = BigInt.parse('9223372036854775807');
}
