abstract final class PersianFormat {
  static const _digits = '۰۱۲۳۴۵۶۷۸۹';

  static String integer(int value) {
    final ascii = value.toString();
    final grouped = StringBuffer();
    for (var index = 0; index < ascii.length; index++) {
      if (index > 0 && (ascii.length - index) % 3 == 0) {
        grouped.write('٬');
      }
      grouped.write(ascii[index]);
    }
    return localizeDigits(grouped.toString());
  }

  static String areaSquareMeters(int squareCentimeters) {
    final whole = squareCentimeters ~/ 10000;
    final fraction = (squareCentimeters % 10000).toString().padLeft(4, '0');
    final trimmed = fraction.replaceFirst(RegExp(r'0+$'), '');
    final text = trimmed.isEmpty ? '$whole' : '$whole٫$trimmed';
    return localizeDigits(text);
  }

  static String localizeDigits(String value) {
    return String.fromCharCodes(
      value.runes.map((rune) {
        if (rune >= 0x30 && rune <= 0x39) {
          return _digits.codeUnitAt(rune - 0x30);
        }
        return rune;
      }),
    );
  }
}
