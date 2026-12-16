import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/fake_repositories.dart';

void main() {
  testWidgets('browse, filter, inspect, and bookmark a product', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([
      sampleProduct(),
      sampleProduct(
        id: 2,
        name: 'محصول آبی',
        widthCm: 30,
        heightCm: 60,
        colorName: 'آبی',
        colorHex: '#718A9A',
        surface: 'مات',
        category: 'نما',
      ),
    ]);
    final bookmarks = MemoryBookmarkRepository();
    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: bookmarks),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('فیلترها'));
    await tester.pumpAndSettle();
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.tap(dropdowns.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('۳۰ × ۶۰ سانتی‌متر').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('نمایش نتایج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('محصول آبی'));
    await tester.pumpAndSettle();

    expect(find.text('محصول آبی'), findsOneWidget);
    await tester.tap(find.text('افزودن به علاقه‌مندی‌ها'));
    await tester.pumpAndSettle();
    expect(bookmarks.productIds, {2});
    expect(find.text('حذف از علاقه‌مندی‌ها'), findsOneWidget);
    await tester.tap(find.byTooltip('بستن جزئیات'));
    await tester.pumpAndSettle();
  });
}
