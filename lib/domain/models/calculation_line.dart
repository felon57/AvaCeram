class CalculationLine {
  const CalculationLine({
    required this.productId,
    required this.requestedAreaHundredths,
    required this.tileCount,
    required this.suppliedAreaSquareCentimeters,
    required this.linePriceToman,
  });

  final int productId;
  final int requestedAreaHundredths;
  final int tileCount;
  final int suppliedAreaSquareCentimeters;
  final int linePriceToman;
}

class CalculationSummary {
  const CalculationSummary({
    required this.suppliedAreaSquareCentimeters,
    required this.totalPriceToman,
    required this.validLineCount,
  });

  final int suppliedAreaSquareCentimeters;
  final int totalPriceToman;
  final int validLineCount;
}
