import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/fake_repositories.dart';

void main() {
  testWidgets('bookmark a product, calculate, and inspect its estimate', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([sampleProduct()]);
    final bookmarks = MemoryBookmarkRepository();
    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: bookmarks),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('افزودن به علاقه‌مندی‌ها').first);
    await tester.pumpAndSettle();
    expect(bookmarks.productIds, {1});

    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '۱');
    await tester.pumpAndSettle();
    expect(find.text('۲ کاشی'), findsOneWidget);
    await tester.tap(find.text('پیش‌نمایش پیش‌فاکتور'));
    await tester.pumpAndSettle();
    expect(find.text('پیش‌نمایش پیش‌فاکتور'), findsOneWidget);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      contains('۱۴٬۴۰۰ تومان'),
    );
  });
}
