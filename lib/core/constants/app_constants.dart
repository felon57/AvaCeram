import 'package:flutter/widgets.dart';

abstract final class AppConstants {
  static const locale = Locale('fa');
  static const textDirection = TextDirection.rtl;
  static const tomanLabel = 'تومان';
}

abstract final class AppSpacing {
  static const double xSmall = 8;
  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;
  static const double xLarge = 32;
}

abstract final class AppRadii {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
}
