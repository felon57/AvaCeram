import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/domain/models/calculation_line.dart';
import 'package:ava_ceram/features/calculation/providers/calculation_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_repositories.dart';

void main() {
  test('validates localized area input through the shared domain parser', () {
    final provider = CalculationProvider();
    final product = sampleProduct();

    provider.setArea(product.id!, '۱٫۰۰');
    final valid = provider.lineFor(product);
    expect(valid, isA<AppSuccess<CalculationLine?>>());

    provider.setArea(product.id!, '1,000');
    final invalid = provider.lineFor(product);
    expect(invalid, isA<AppFailure<CalculationLine?>>());
  });

  test('recalculates the same area when product dimensions change', () {
    final provider = CalculationProvider();
    final original = sampleProduct();
    provider.setArea(original.id!, '1');

    final before = provider.lineFor(original);
    final changed = provider.lineFor(
      sampleProduct(id: original.id!, widthCm: 30, heightCm: 60),
    );

    expect(before, isA<AppSuccess<CalculationLine?>>());
    expect(changed, isA<AppSuccess<CalculationLine?>>());
    expect((before as AppSuccess<CalculationLine?>).value!.tileCount, 2);
    expect((changed as AppSuccess<CalculationLine?>).value!.tileCount, 6);
  });
}
