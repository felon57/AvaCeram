import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ava_ceram/shared/widgets/product_image.dart';

import '../support/fake_repositories.dart';

void main() {
  testWidgets('shows category tabs and a responsive product grid', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([
      sampleProduct(),
      sampleProduct(
        id: 2,
        name: 'محصول آبی',
        category: 'نما',
        widthCm: 30,
        heightCm: 60,
        colorName: 'آبی',
        colorHex: '#718A9A',
        surface: 'مات',
      ),
    ]);
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: MemoryBookmarkRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('بین کابینتی'), findsWidgets);
    expect(find.text('نما'), findsWidgets);
    expect(find.text('محصول نمونه'), findsOneWidget);
    expect(find.text('محصول آبی'), findsOneWidget);

    await tester.tap(find.text('نما').first);
    await tester.pumpAndSettle();
    expect(find.text('محصول آبی'), findsOneWidget);
    expect(find.text('محصول نمونه'), findsNothing);
  });

  testWidgets('combines dimensions, color, and surface filters', (
    tester,
  ) async {
    final catalog = MemoryCatalogRepository([
      sampleProduct(),
      sampleProduct(
        id: 2,
        name: 'محصول آبی',
        category: 'نما',
        widthCm: 30,
        heightCm: 60,
        colorName: 'آبی',
        colorHex: '#718A9A',
        surface: 'مات',
      ),
    ]);
    await tester.pumpWidget(
      testApplication(catalog: catalog, bookmarks: MemoryBookmarkRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('فیلترها'));
    await tester.pumpAndSettle();

    final dropdowns = find.byType(DropdownButtonFormField<String>);
    await tester.tap(dropdowns.at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('۳۰ × ۶۰ سانتی‌متر').last);
    await tester.pumpAndSettle();

    await tester.tap(dropdowns.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('آبی').last);
    await tester.pumpAndSettle();

    await tester.tap(dropdowns.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مات').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('نمایش نتایج'));
    await tester.pumpAndSettle();

    expect(find.text('محصول آبی'), findsOneWidget);
    expect(find.text('محصول نمونه'), findsNothing);
  });

  testWidgets('opens product details and bookmarks from the detail sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([sampleProduct()]),
        bookmarks: MemoryBookmarkRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('محصول نمونه'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('محصول نمونه'));
    await tester.pumpAndSettle();

    expect(find.textContaining('آوا'), findsWidgets);
    expect(find.textContaining('بین کابینتی'), findsWidgets);
    expect(find.textContaining('۶۰ × ۱۲۰ سانتی‌متر'), findsOneWidget);
    expect(find.text('۴ فیس'), findsOneWidget);
    expect(find.text('افزودن به علاقه‌مندی‌ها'), findsOneWidget);
    expect(find.byType(ProductImage), findsNWidgets(2));

    await tester.ensureVisible(find.text('افزودن به علاقه‌مندی‌ها'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افزودن به علاقه‌مندی‌ها'));
    await tester.pumpAndSettle();
    expect(find.text('حذف از علاقه‌مندی‌ها'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('محصول نمونه'), findsOneWidget);
  });
}
