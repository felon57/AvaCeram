import 'package:ava_ceram/core/constants/app_constants.dart';
import 'package:ava_ceram/core/constants/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shared app foundation uses Persian RTL and Material 3 theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: AppConstants.locale,
        supportedLocales: const [AppConstants.locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light(),
        home: const Directionality(
          textDirection: AppConstants.textDirection,
          child: Scaffold(body: Text('آوا سرام')),
        ),
      ),
    );

    expect(find.text('آوا سرام'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('آوا سرام'))),
      TextDirection.rtl,
    );
    expect(
      Theme.of(tester.element(find.text('آوا سرام'))).useMaterial3,
      isTrue,
    );
    expect(
      Theme.of(
        tester.element(find.text('آوا سرام')),
      ).textTheme.bodyMedium!.fontFamily,
      'Vazirmatn',
    );
  });
}
