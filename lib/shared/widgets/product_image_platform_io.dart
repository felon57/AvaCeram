import 'dart:io';

import 'package:flutter/material.dart';

Widget buildProductImage(
  String imagePath, {
  required BoxFit fit,
  required IconData placeholderIcon,
  required Color color,
}) {
  final file = File(imagePath);
  return Image.file(
    file,
    fit: fit,
    errorBuilder: (_, _, _) => _placeholder(color, placeholderIcon),
  );
}

Widget _placeholder(Color color, IconData icon) => ColoredBox(
  color: color,
  child: Center(child: Icon(icon, size: 36)),
);
