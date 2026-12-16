import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_repositories.dart';

void main() {
  testWidgets('shows bookmarked products and exact calculation preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([sampleProduct()]),
        bookmarks: MemoryBookmarkRepository({1}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();
    expect(find.text('محصول نمونه'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '۱');
    await tester.pumpAndSettle();
    expect(find.text('۲ کاشی'), findsOneWidget);
    expect(find.textContaining('۱٫۴۴ م² تحویلی'), findsOneWidget);
    expect(find.text('۱۴٬۴۰۰ تومان'), findsNWidgets(2));

    await tester.ensureVisible(find.text('پیش‌نمایش پیش‌فاکتور'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پیش‌نمایش پیش‌فاکتور'));
    await tester.pumpAndSettle();
    final invoice = find.byType(AlertDialog);
    expect(
      find.descendant(of: invoice, matching: find.text('محصول نمونه')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: invoice, matching: find.text('مساحت درخواستی')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: invoice, matching: find.text('۱ m²')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: invoice, matching: find.text('قیمت هر m²')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: invoice, matching: find.text('جمع کل پیش‌فاکتور')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: invoice, matching: find.text('جمع محصول')),
      findsOneWidget,
    );
    expect(find.text('اشتراک‌گذاری'), findsNothing);
    expect(find.text('چاپ'), findsNothing);
  });

  testWidgets('empty bookmark list explains why calculation is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([sampleProduct()]),
        bookmarks: MemoryBookmarkRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();

    expect(
      find.text('هنوز محصولی به علاقه‌مندی‌ها اضافه نشده است.'),
      findsOneWidget,
    );
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byIcon(Icons.filter_alt), findsOneWidget);
    await tester.tap(find.byTooltip('نمایش همه محصولات'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.filter_alt_off), findsOneWidget);
    expect(find.text('محصول نمونه'), findsOneWidget);
  });
}
