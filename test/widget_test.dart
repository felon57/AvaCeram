import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_repositories.dart';

void main() {
  testWidgets('browses catalog and calculates in Persian RTL', (tester) async {
    final catalog = MemoryCatalogRepository([sampleProduct()]);
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      testApplication(
        catalog: catalog,
        bookmarks: MemoryBookmarkRepository({1}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('محصول نمونه'), findsOneWidget);
    expect(find.text('نمایشگاه'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('محصول نمونه'))),
      TextDirection.rtl,
    );

    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();
    expect(find.text('محاسبه و پیش‌فاکتور'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '۱');
    await tester.pumpAndSettle();

    expect(find.text('۲ کاشی'), findsOneWidget);
    expect(find.text('۱۴٬۴۰۰ تومان'), findsNWidgets(2));
    expect(find.text('پیش‌نمایش پیش‌فاکتور'), findsOneWidget);
    await tester.ensureVisible(find.text('پیش‌نمایش پیش‌فاکتور'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پیش‌نمایش پیش‌فاکتور'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('پیش‌نمایش پیش‌فاکتور'),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      contains('۱۴٬۴۰۰ تومان'),
    );
    expect(find.text('اشتراک‌گذاری'), findsNothing);
  });

  testWidgets('deletes a product only after confirmation', (tester) async {
    final catalog = MemoryCatalogRepository([sampleProduct()]);
    final bookmarks = MemoryBookmarkRepository({1});
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: bookmarks),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('عملیات محصول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('از کاتالوگ حذف شود؟'), findsOneWidget);

    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(catalog.products, hasLength(1));
    expect(bookmarks.productIds, contains(1));

    await tester.tap(find.byTooltip('عملیات محصول'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف محصول').last);
    await tester.pumpAndSettle();
    expect(find.text('کاتالوگ شما هنوز خالی است.'), findsOneWidget);
    expect(catalog.products, isEmpty);
    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();
    expect(
      find.text('هنوز محصولی به علاقه‌مندی‌ها اضافه نشده است.'),
      findsOneWidget,
    );
  });
}
