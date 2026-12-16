import 'package:flutter/foundation.dart';

class ManagementProvider extends ChangeNotifier {
  String query = '';

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }
}
