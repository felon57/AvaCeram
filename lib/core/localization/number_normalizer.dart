abstract final class NumberNormalizer {
  static String? normalize(String input, {bool allowDecimal = false}) {
    final output = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x06F0 && rune <= 0x06F9) {
        output.writeCharCode(0x30 + rune - 0x06F0);
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        output.writeCharCode(0x30 + rune - 0x0660);
      } else if (rune == 0x066B && allowDecimal) {
        output.write('.');
      } else if (rune == 0x066C || rune == 0x002C) {
        return null;
      } else {
        output.writeCharCode(rune);
      }
    }
    return output.toString();
  }
}
