import 'package:flutter/foundation.dart';

class ExhibitionProvider extends ChangeNotifier {
  String? category;
  String? color;
  String? surface;
  int? widthCm;
  int? heightCm;

  bool get hasFilters =>
      category != null ||
      color != null ||
      surface != null ||
      widthCm != null ||
      heightCm != null;

  String? get dimensions =>
      widthCm == null || heightCm == null ? null : '$widthCm×$heightCm';

  void setCategory(String? value) {
    category = value;
    notifyListeners();
  }

  void setColor(String? value) {
    color = value;
    notifyListeners();
  }

  void setSurface(String? value) {
    surface = value;
    notifyListeners();
  }

  void setDimensions(int? width, int? height) {
    widthCm = width;
    heightCm = height;
    notifyListeners();
  }

  void clear() {
    category = null;
    color = null;
    surface = null;
    widthCm = null;
    heightCm = null;
    notifyListeners();
  }
}
