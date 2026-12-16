import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/fake_repositories.dart';

void main() {
  testWidgets('edit a catalog product and observe the shared Exhibition', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([sampleProduct()]);
    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: MemoryBookmarkRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('محصول نمونه'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'محصول ویرایش‌شده',
    );
    await tester.tap(find.text('ذخیره محصول'));
    await tester.pumpAndSettle();

    expect(catalog.products.single.name, 'محصول ویرایش‌شده');
    await tester.tap(find.text('نمایشگاه').last);
    await tester.pumpAndSettle();
    expect(find.text('محصول ویرایش‌شده'), findsOneWidget);
  });
}
