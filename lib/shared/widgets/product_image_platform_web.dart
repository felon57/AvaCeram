import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

Widget buildProductImage(
  String imagePath, {
  required BoxFit fit,
  required IconData placeholderIcon,
  required Color color,
}) {
  if (!imagePath.startsWith('data:image/')) {
    return _placeholder(color, placeholderIcon);
  }
  final separator = imagePath.indexOf(',');
  if (separator < 0) {
    return _placeholder(color, placeholderIcon);
  }
  try {
    final bytes = base64Decode(imagePath.substring(separator + 1));
    return Image.memory(
      Uint8List.fromList(bytes),
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(color, placeholderIcon),
    );
  } on FormatException {
    return _placeholder(color, placeholderIcon);
  }
}

Widget _placeholder(Color color, IconData icon) => ColoredBox(
  color: color,
  child: Center(child: Icon(icon, size: 36)),
);
