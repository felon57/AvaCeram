import 'package:flutter/material.dart';

import '../../core/errors/app_result.dart';
import '../../core/localization/app_messages.dart';

String errorMessage(AppError error) =>
    AppMessages.lookup(error.messageKey) ??
    'عملیات انجام نشد. دوباره تلاش کنید.';

class AppErrorText extends StatelessWidget {
  const AppErrorText({required this.error, super.key});

  final AppError? error;

  @override
  Widget build(BuildContext context) {
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        errorMessage(error!),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
        textAlign: TextAlign.center,
      ),
    );
  }
}
