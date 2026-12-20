import 'dart:typed_data';

import 'product_texture_loader_stub.dart'
    if (dart.library.io) 'product_texture_loader_io.dart'
    if (dart.library.html) 'product_texture_loader_web.dart'
    as platform;

Future<Uint8List?> loadProductTextureBytes(String imagePath) =>
    platform.loadProductTextureBytes(imagePath);
