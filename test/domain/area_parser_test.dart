import 'package:ava_ceram/core/errors/app_result.dart';
import 'package:ava_ceram/domain/usecases/area_parser.dart';
import 'package:ava_ceram/domain/usecases/integer_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AreaParser', () {
    test('parses ASCII decimals directly to hundredths', () {
      expect(_parsed('1.25'), 125);
      expect(_parsed('0.5'), 50);
      expect(_parsed('12'), 1200);
    });

    test('normalizes Persian and Arabic-Indic digits', () {
      expect(_parsed('۱٫۲۵'), 125);
      expect(_parsed('١.٢٥'), 125);
      expect(_parsed('۰۰٫۰۱'), 1);
    });

    test('rejects invalid precision and ambiguous grouping separators', () {
      for (final input in [
        '0',
        '0.00',
        '-1',
        '1.234',
        '1,25',
        '1٬۲۵',
        '1٫2٫3',
      ]) {
        expect(AreaParser.parseHundredths(input), isA<AppFailure<int>>());
      }
    });

    test('rejects values outside the supported integer range', () {
      expect(
        AreaParser.parseHundredths('999999999999999999999999'),
        isA<AppFailure<int>>(),
      );
    });
  });

  test('IntegerParser normalizes localized digits for catalog numbers', () {
    final persian = IntegerParser.parseNonNegative('۶۰', field: 'widthCm');
    final arabic = IntegerParser.parseNonNegative('١٢٠', field: 'heightCm');

    expect(_integer(persian), 60);
    expect(_integer(arabic), 120);
    expect(
      IntegerParser.parseNonNegative('۱٬۲۰۰', field: 'price'),
      isA<AppFailure<int>>(),
    );
    expect(
      IntegerParser.parseNonNegative(
        '999999999999999999999999999999',
        field: 'price',
      ),
      isA<AppFailure<int>>(),
    );
  });

  test('domain errors resolve to Persian user messages', () {
    final result = AreaParser.parseHundredths('1.234');
    final error = (result as AppFailure<int>).error;

    expect(error.localizedMessage, isNotEmpty);
  });
}

int _parsed(String input) {
  final result = AreaParser.parseHundredths(input);
  return switch (result) {
    AppSuccess<int>(:final value) => value,
    AppFailure<int>() => throw StateError('Expected valid area: $input'),
  };
}

int _integer(AppResult<int> result) {
  return switch (result) {
    AppSuccess<int>(:final value) => value,
    AppFailure<int>() => throw StateError('Expected valid integer'),
  };
}
