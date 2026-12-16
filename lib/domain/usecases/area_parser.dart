import '../../core/errors/app_result.dart';
import '../../core/localization/number_normalizer.dart';

abstract final class AreaParser {
  static AppResult<int> parseHundredths(String input) {
    final normalized = NumberNormalizer.normalize(
      input.trim(),
      allowDecimal: true,
    );
    if (normalized == null ||
        !RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(normalized)) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'area.invalid_format',
          field: 'requestedArea',
        ),
      );
    }

    final parts = normalized.split('.');
    final whole = BigInt.tryParse(parts.first);
    final fraction = parts.length == 1
        ? BigInt.zero
        : BigInt.tryParse(parts.last.padRight(2, '0'));
    if (whole == null || fraction == null) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'area.invalid_format',
          field: 'requestedArea',
        ),
      );
    }

    final hundredths = whole * BigInt.from(100) + fraction;
    if (hundredths > _maxSafeInt) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.overflow,
          messageKey: 'area.value_out_of_range',
          field: 'requestedArea',
        ),
      );
    }
    if (hundredths <= BigInt.zero) {
      return const AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'area.must_be_positive',
          field: 'requestedArea',
        ),
      );
    }
    return AppSuccess(hundredths.toInt());
  }

  static final _maxSafeInt = BigInt.parse('9223372036854775807');
}
