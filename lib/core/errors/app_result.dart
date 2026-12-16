import '../localization/app_messages.dart';

enum AppErrorCode { validation, storage, notFound, image, overflow }

class AppError {
  const AppError({
    required this.code,
    required this.messageKey,
    this.field,
    this.cause,
  });

  final AppErrorCode code;
  final String messageKey;
  final String? field;
  final AppError? cause;

  String? get localizedMessage => AppMessages.lookup(messageKey);
}

sealed class AppResult<T> {
  const AppResult();
}

final class AppSuccess<T> extends AppResult<T> {
  const AppSuccess(this.value, {this.warnings = const []});

  final T value;
  final List<AppError> warnings;
}

final class AppFailure<T> extends AppResult<T> {
  const AppFailure(this.error);

  final AppError error;
}
