import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ava_ceram/features/simulator/models/simulator_scene.dart';
import 'package:ava_ceram/features/simulator/widgets/tile_surface_overlay.dart';

import '../support/fake_repositories.dart';

void main() {
  test(
    'uses every bundled kitchen and bathroom photo with its real aspect ratio',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final kitchenAssets = manifest
          .listAssets()
          .where(
            (asset) =>
                asset.startsWith('assets/photos/kitchen/') &&
                _isSceneImage(asset),
          )
          .toSet();
      final bathroomAssets = manifest
          .listAssets()
          .where(
            (asset) =>
                asset.startsWith('assets/photos/bathroom/') &&
                _isSceneImage(asset),
          )
          .toSet();
      expect(
        SimulatorScene.backsplashScenes
            .map((scene) => scene.imageAsset)
            .toSet(),
        kitchenAssets,
      );
      expect(
        SimulatorScene.bathroomScenes.map((scene) => scene.imageAsset).toSet(),
        bathroomAssets,
      );

      for (final scene in [
        ...SimulatorScene.bathroomScenes,
        ...SimulatorScene.backsplashScenes,
      ]) {
        expect(scene.surfaces, isNotEmpty);
        for (final surface in scene.surfaces) {
          expect(surface.polygons, isNotEmpty);
          expect(surface.maskAsset, isNotNull);
          for (final polygon in surface.polygons) {
            expect(polygon, hasLength(4));
            // Perspective quads may extend outside the photo (real corners
            // of the floor/wall plane); visibility comes from maskAsset.
            expect(
              polygon.every((p) => p.dx.isFinite && p.dy.isFinite),
              isTrue,
            );
          }
          for (final mask in surface.foregroundMasks) {
            expect(mask, hasLength(4));
          }
        }
        final data = await rootBundle.load(scene.imageAsset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        expect(
          scene.aspectRatio,
          closeTo(frame.image.width / frame.image.height, 0.001),
        );
        frame.image.dispose();
        codec.dispose();
      }
    },
  );

  test(
    'projects a complete tile field and cuts foreground objects out',
    () async {
      final textureRecorder = ui.PictureRecorder();
      Canvas(textureRecorder).drawColor(Colors.red, BlendMode.src);
      final texture = await textureRecorder.endRecording().toImage(16, 16);
      final scene = SimulatorScene(
        id: 'test',
        environment: SimulatorEnvironment.backsplash,
        imageAsset: '',
        aspectRatio: 1,
        referenceRoomWidthCm: 300,
        surfaces: const [],
      );
      const surface = SimulatorSurface(
        id: 'backsplash',
        label: 'بین کابینت',
        polygons: [
          [
            Offset(0.1, 0.1),
            Offset(0.9, 0.2),
            Offset(0.8, 0.85),
            Offset(0.2, 0.8),
          ],
        ],
        foregroundMasks: [
          [
            Offset(0.0, 0.3),
            Offset(0.55, 0.3),
            Offset(0.55, 0.6),
            Offset(0.0, 0.6),
          ],
        ],
      );
      final recorder = ui.PictureRecorder();
      TileSurfacePainter(
        texture: texture,
        scene: scene,
        surface: surface,
        productWidthCm: 30,
        productHeightCm: 60,
      ).paint(Canvas(recorder), const Size(100, 100));
      final rendered = await recorder.endRecording().toImage(100, 100);
      final pixels = (await rendered.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;

      int channel(int x, int y, int offset) =>
          pixels.getUint8((y * rendered.width + x) * 4 + offset);
      expect(channel(70, 30, 0), greaterThan(200));
      expect(channel(70, 30, 3), greaterThan(200));
      expect(channel(25, 50, 3), 0);
      expect(channel(47, 45, 3), 0);
      expect(channel(5, 5, 3), 0);

      rendered.dispose();
      texture.dispose();
    },
  );

  testWidgets(
    'uses only favorite products and keeps bathroom surfaces separate',
    (tester) async {
      final catalog = MemoryCatalogRepository([
        sampleProduct(id: 1, imagePath: ''),
        sampleProduct(id: 2, name: 'محصول دوم', widthCm: 30, heightCm: 60),
        sampleProduct(id: 3, name: 'محصول ذخیره‌نشده'),
      ]);
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        testApplication(
          catalog: catalog,
          bookmarks: MemoryBookmarkRepository({1, 2}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('شبیه‌ساز').last);
      await tester.pumpAndSettle();

      expect(find.text('محصول نمونه'), findsOneWidget);
      expect(find.text('محصول دوم'), findsOneWidget);
      expect(find.text('محصول ذخیره‌نشده'), findsNothing);
      expect(find.text('دیوار'), findsOneWidget);
      expect(find.text('کف'), findsOneWidget);

      await tester.ensureVisible(find.text('کف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('کف'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('simulator-product-2')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('simulator-product-2')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('simulator-product-2')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('دیوار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('دیوار'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('simulator-product-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('simulator-product-1')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('simulator-product-1')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('simulator-scene-bathroom-natural')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byTooltip('تصویر قبلی'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تصویر قبلی'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('کف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('کف'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('simulator-product-2')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'backsplash scene has no wall or floor choices and cycles images',
    (tester) async {
      await tester.pumpWidget(
        testApplication(
          catalog: MemoryCatalogRepository([sampleProduct()]),
          bookmarks: MemoryBookmarkRepository({1}),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('شبیه‌ساز').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('بین کابینت').first);
      await tester.pumpAndSettle();

      expect(find.text('دیوار'), findsNothing);
      expect(find.text('کف'), findsNothing);
      expect(find.text('بین کابینت'), findsWidgets);
      expect(
        find.byKey(const ValueKey('simulator-scene-kitchen-grey-square')),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('simulator-scene-kitchen-white-subway')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('simulator-scene-kitchen-sandstone')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تصویر بعدی'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('simulator-scene-kitchen-ribbed')),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows an actionable message when favorites are empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApplication(
        catalog: MemoryCatalogRepository([sampleProduct()]),
        bookmarks: MemoryBookmarkRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('شبیه‌ساز').last);
    await tester.pumpAndSettle();

    expect(
      find.text('هنوز محصولی به علاقه‌مندی‌ها اضافه نشده است.'),
      findsOneWidget,
    );
    expect(find.textContaining('از نمایشگاه'), findsOneWidget);
  });
}

bool _isSceneImage(String asset) =>
    asset.endsWith('.jpg') ||
    asset.endsWith('.jpeg') ||
    asset.endsWith('.webp');
