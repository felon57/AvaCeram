import 'product_image_platform_stub.dart'
    if (dart.library.io) 'product_image_platform_io.dart'
    if (dart.library.html) 'product_image_platform_web.dart'
    as platform;

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.broken_image_outlined,
    super.key,
  });

  final String imagePath;
  final BoxFit fit;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) => platform.buildProductImage(
    imagePath,
    fit: fit,
    placeholderIcon: placeholderIcon,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
  );
}
