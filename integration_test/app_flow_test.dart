import 'package:ava_ceram/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('production application opens the three offline workspaces', (
    tester,
  ) async {
    await tester.pumpWidget(const AvaCeramApp());
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('کاشی مناسب فضای شما'), findsOneWidget);

    await tester.tap(find.text('مدیریت').last);
    await tester.pumpAndSettle();
    expect(find.text('مدیریت محصولات'), findsOneWidget);

    await tester.tap(find.text('محاسبه').last);
    await tester.pumpAndSettle();
    expect(find.text('محاسبه و پیش‌فاکتور'), findsOneWidget);
  });
}
