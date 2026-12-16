import '../../core/errors/app_result.dart';
import '../../core/localization/number_normalizer.dart';

abstract final class IntegerParser {
  static AppResult<int> parseNonNegative(
    String input, {
    required String field,
  }) {
    final normalized = NumberNormalizer.normalize(input.trim());
    if (normalized == null || !RegExp(r'^\d+$').hasMatch(normalized)) {
      return AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'number.invalid_integer',
          field: field,
        ),
      );
    }

    final value = BigInt.tryParse(normalized);
    if (value == null) {
      return AppFailure(
        AppError(
          code: AppErrorCode.validation,
          messageKey: 'number.invalid_integer',
          field: field,
        ),
      );
    }
    if (value > _maxSafeInt) {
      return AppFailure(
        AppError(
          code: AppErrorCode.overflow,
          messageKey: 'number.value_out_of_range',
          field: field,
        ),
      );
    }
    return AppSuccess(value.toInt());
  }

  static final _maxSafeInt = BigInt.parse('9223372036854775807');
}
