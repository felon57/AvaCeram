import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_theme.dart';
import 'core/providers/app_providers.dart';
import 'app_shell.dart';

class AvaCeramApp extends StatelessWidget {
  const AvaCeramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders.forApplication(
      child: MaterialApp(
        title: 'آوا سرام',
        locale: AppConstants.locale,
        supportedLocales: const [AppConstants.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light(),
        home: const MainShell(),
      ),
    );
  }
}
