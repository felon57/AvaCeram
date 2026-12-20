import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/product.dart';
import '../models/simulator_scene.dart';
import '../utils/product_texture_loader.dart';

class TileSurfaceOverlay extends StatefulWidget {
  const TileSurfaceOverlay({
    required this.scene,
    required this.surface,
    required this.product,
    super.key,
  });

  final SimulatorScene scene;
  final SimulatorSurface surface;
  final Product product;

  @override
  State<TileSurfaceOverlay> createState() => _TileSurfaceOverlayState();
}

class _TileSurfaceOverlayState extends State<TileSurfaceOverlay> {
  late Future<ui.Image?> _textureFuture;
  ui.Image? _ownedTexture;
  int _textureRequest = 0;

  @override
  void initState() {
    super.initState();
    _textureFuture = _loadTexture(widget.product.imagePath);
  }

  @override
  void didUpdateWidget(covariant TileSurfaceOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.imagePath != widget.product.imagePath) {
      _textureFuture = _loadTexture(widget.product.imagePath);
    }
  }

  Future<ui.Image?> _loadTexture(String imagePath) async {
    final request = ++_textureRequest;
    final bytes = await loadProductTextureBytes(imagePath);
    if (bytes == null || bytes.isEmpty) {
      return null;
    }
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 512);
    try {
      final frame = await codec.getNextFrame();
      final previous = _ownedTexture;
      if (mounted && request == _textureRequest) {
        _ownedTexture = frame.image;
        previous?.dispose();
        return frame.image;
      }
      frame.image.dispose();
      return null;
    } finally {
      codec.dispose();
    }
  }

  @override
  void dispose() {
    _textureRequest++;
    _ownedTexture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ui.Image?>(
      future: _textureFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _TextureNotice(
            message: 'تصویر محصول بارگذاری نشد.',
            icon: Icons.error_outline,
          );
        }
        final texture = snapshot.data;
        if (texture == null) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          return const _TextureNotice(
            message: 'تصویر این محصول برای شبیه‌سازی موجود نیست.',
            icon: Icons.image_not_supported_outlined,
          );
        }
        return CustomPaint(
          painter: TileSurfacePainter(
            texture: texture,
            scene: widget.scene,
            surface: widget.surface,
            productWidthCm: widget.product.widthCm,
            productHeightCm: widget.product.heightCm,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _TextureNotice extends StatelessWidget {
  const _TextureNotice({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TileSurfacePainter extends CustomPainter {
  const TileSurfacePainter({
    required this.texture,
    required this.scene,
    required this.surface,
    required this.productWidthCm,
    required this.productHeightCm,
  });

  final ui.Image texture;
  final SimulatorScene scene;
  final SimulatorSurface surface;
  final int productWidthCm;
  final int productHeightCm;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / scene.referenceRoomWidthCm;
    if (scale <= 0 || productWidthCm <= 0 || productHeightCm <= 0) {
      return;
    }
    final shaderTransform = Float64List.fromList([
      texture.width / productWidthCm,
      0,
      0,
      0,
      0,
      texture.height / productHeightCm,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      0,
      1,
    ]);
    final textureShader = ui.ImageShader(
      texture,
      TileMode.repeated,
      TileMode.repeated,
      shaderTransform,
    );
    final texturePaint = Paint()
      ..shader = textureShader
      ..color = const Color.fromARGB(245, 255, 255, 255);
    final groutPaint = Paint()
      ..color = const Color.fromARGB(125, 35, 32, 29)
      ..strokeWidth = surface.groutWidthCm
      ..style = PaintingStyle.stroke;

    for (final normalizedPolygon in surface.polygons) {
      if (normalizedPolygon.length != 4) {
        continue;
      }
      final points = normalizedPolygon
          .map((point) => Offset(point.dx * size.width, point.dy * size.height))
          .toList(growable: false);
      final averageWidth =
          ((points[0] - points[1]).distance +
              (points[3] - points[2]).distance) /
          2;
      final averageHeight =
          ((points[0] - points[3]).distance +
              (points[1] - points[2]).distance) /
          2;
      final worldWidth = averageWidth / scale;
      final worldHeight = averageHeight / scale;
      if (worldWidth <= 0 || worldHeight <= 0) {
        continue;
      }

      var polygonPath = Path()..addPolygon(points, true);
      for (final mask in surface.foregroundMasks) {
        if (mask.length != 4) {
          continue;
        }
        final maskPath = Path()
          ..addPolygon(
            mask
                .map(
                  (point) =>
                      Offset(point.dx * size.width, point.dy * size.height),
                )
                .toList(growable: false),
            true,
          );
        polygonPath = Path.combine(
          PathOperation.difference,
          polygonPath,
          maskPath,
        );
      }

      canvas.save();
      canvas.clipPath(polygonPath);
      canvas.transform(_projectiveTransform(points, worldWidth, worldHeight));
      canvas.drawRect(
        Rect.fromLTWH(0, 0, worldWidth, worldHeight),
        texturePaint,
      );
      _drawGrout(
        canvas,
        worldWidth: worldWidth,
        worldHeight: worldHeight,
        paint: groutPaint,
      );
      canvas.restore();
    }
  }

  Float64List _projectiveTransform(
    List<Offset> corners,
    double worldWidth,
    double worldHeight,
  ) {
    final p0 = corners[0];
    final p1 = corners[1];
    final p2 = corners[2];
    final p3 = corners[3];
    final dx1 = p1.dx - p2.dx;
    final dx2 = p3.dx - p2.dx;
    final dx3 = p0.dx - p1.dx + p2.dx - p3.dx;
    final dy1 = p1.dy - p2.dy;
    final dy2 = p3.dy - p2.dy;
    final dy3 = p0.dy - p1.dy + p2.dy - p3.dy;

    var g = 0.0;
    var h = 0.0;
    if (dx3.abs() > 1e-8 || dy3.abs() > 1e-8) {
      final divisor = dx1 * dy2 - dx2 * dy1;
      if (divisor.abs() > 1e-8) {
        g = (dx3 * dy2 - dx2 * dy3) / divisor;
        h = (dx1 * dy3 - dx3 * dy1) / divisor;
      }
    }

    final a = p1.dx - p0.dx + g * p1.dx;
    final b = p3.dx - p0.dx + h * p3.dx;
    final d = p1.dy - p0.dy + g * p1.dy;
    final e = p3.dy - p0.dy + h * p3.dy;

    return Float64List.fromList([
      a / worldWidth,
      d / worldWidth,
      0,
      g / worldWidth,
      b / worldHeight,
      e / worldHeight,
      0,
      h / worldHeight,
      0,
      0,
      1,
      0,
      p0.dx,
      p0.dy,
      0,
      1,
    ]);
  }

  void _drawGrout(
    Canvas canvas, {
    required double worldWidth,
    required double worldHeight,
    required Paint paint,
  }) {
    for (var x = 0.0; x <= worldWidth; x += productWidthCm) {
      canvas.drawLine(Offset(x, 0), Offset(x, worldHeight), paint);
    }
    for (var y = 0.0; y <= worldHeight; y += productHeightCm) {
      canvas.drawLine(Offset(0, y), Offset(worldWidth, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant TileSurfacePainter oldDelegate) {
    return oldDelegate.texture != texture ||
        oldDelegate.scene.id != scene.id ||
        oldDelegate.surface != surface ||
        oldDelegate.productWidthCm != productWidthCm ||
        oldDelegate.productHeightCm != productHeightCm;
  }
}
