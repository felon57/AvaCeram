import 'package:flutter/material.dart';

Widget buildProductImage(
  String imagePath, {
  required BoxFit fit,
  required IconData placeholderIcon,
  required Color color,
}) {
  return _placeholder(color, placeholderIcon);
}

Widget _placeholder(Color color, IconData icon) => ColoredBox(
  color: color,
  child: Center(child: Icon(icon, size: 36)),
);
