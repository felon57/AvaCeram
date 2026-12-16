import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_repositories.dart';

void main() {
  testWidgets('filters management products by search text', (tester) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([
          sampleProduct(),
          sampleProduct(id: 2, name: 'کاشی دوم', category: 'سرویسی'),
        ]),
        bookmarks: MemoryBookmarkRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'کاشی دوم');
    await tester.pumpAndSettle();
    expect(find.text('کاشی دوم'), findsNWidgets(2));
    expect(find.text('محصول نمونه'), findsNothing);
  });

  testWidgets('validates required fields before saving a product', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([]);
    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: MemoryBookmarkRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('افزودن محصول'));
    await tester.pumpAndSettle();
    final nameField = tester.widget<TextFormField>(
      find.byType(TextFormField).first,
    );
    expect(nameField.validator?.call(''), 'این فیلد الزامی است.');
    await tester.tap(find.text('ذخیره محصول'));
    await tester.pumpAndSettle();

    expect(find.text('برای محصول یک تصویر انتخاب کنید.'), findsOneWidget);
    expect(catalog.products, isEmpty);
  });

  testWidgets('shows length, surface choices, and grouped price entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([]),
        bookmarks: MemoryBookmarkRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('افزودن محصول'));
    await tester.pumpAndSettle();

    expect(find.text('طول (سانتی‌متر)'), findsOneWidget);
    expect(find.text('ارتفاع (سانتی‌متر)'), findsNothing);

    final priceField = find.byKey(const ValueKey('product-price-input'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -460));
    await tester.pumpAndSettle();
    await tester.enterText(priceField, '1234567');
    await tester.pump();
    final price = tester.widget<TextFormField>(priceField);
    expect(price.controller!.text, '۱٬۲۳۴٬۵۶۷');
    expect(price.validator!(price.controller!.text), isNull);

    final surfaceField = find.ancestor(
      of: find.text('نوع سطح'),
      matching: find.byType(TextFormField),
    );
    await tester.tap(
      find.descendant(
        of: surfaceField,
        matching: find.byTooltip('انتخاب گزینه'),
      ),
    );
    await tester.pumpAndSettle();
    for (final option in ['نانو پولیش', 'مایت', 'براق', 'طرح دار']) {
      expect(find.text(option), findsOneWidget);
    }
  });
}
