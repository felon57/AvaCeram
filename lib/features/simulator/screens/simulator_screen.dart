import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/persian_format.dart';
import '../../../core/providers/bookmark_provider.dart';
import '../../../core/providers/catalog_provider.dart';
import '../../../domain/models/product.dart';
import '../../../shared/widgets/app_error_text.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/section_heading.dart';
import '../models/simulator_scene.dart';
import '../widgets/tile_surface_overlay.dart';

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  SimulatorEnvironment _environment = SimulatorEnvironment.bathroom;
  int _bathroomIndex = 0;
  int _backsplashIndex = 0;
  final Map<String, String> _activeSurfaceByScene = {};
  final Map<String, Map<String, int>> _productBySceneAndSurface = {};

  int get _sceneIndex => switch (_environment) {
    SimulatorEnvironment.bathroom => _bathroomIndex,
    SimulatorEnvironment.backsplash => _backsplashIndex,
  };

  SimulatorScene get _scene =>
      SimulatorScene.forEnvironment(_environment)[_sceneIndex];

  String get _activeSurfaceId =>
      _activeSurfaceByScene[_scene.id] ?? _scene.surfaces.first.id;

  int? _selectedProductId(String sceneId, String surfaceId) =>
      _productBySceneAndSurface[sceneId]?[surfaceId];

  void _moveScene(int offset) {
    setState(() {
      final nextIndex =
          (_sceneIndex +
              offset +
              SimulatorScene.forEnvironment(_environment).length) %
          SimulatorScene.forEnvironment(_environment).length;
      switch (_environment) {
        case SimulatorEnvironment.bathroom:
          _bathroomIndex = nextIndex;
        case SimulatorEnvironment.backsplash:
          _backsplashIndex = nextIndex;
      }
    });
  }

  void _selectEnvironment(SimulatorEnvironment environment) {
    setState(() => _environment = environment);
  }

  void _selectSurface(String surfaceId) {
    setState(() => _activeSurfaceByScene[_scene.id] = surfaceId);
  }

  void _selectProduct(String surfaceId, int productId) {
    setState(() {
      _productBySceneAndSurface.putIfAbsent(_scene.id, () => {})[surfaceId] =
          productId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CatalogProvider, BookmarkProvider>(
      builder: (context, catalog, bookmarks, _) {
        if (catalog.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AppErrorText(error: catalog.error),
            ),
          );
        }
        if (bookmarks.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AppErrorText(error: bookmarks.error),
            ),
          );
        }
        if ((!catalog.hasLoaded && catalog.isLoading) ||
            (!bookmarks.hasLoaded && bookmarks.isLoading)) {
          return const Center(child: CircularProgressIndicator());
        }

        final favorites = catalog.products
            .where(
              (product) =>
                  product.id != null && bookmarks.isBookmarked(product.id!),
            )
            .toList(growable: false);
        final scene = _scene;
        final activeSurface = scene.surfaces.firstWhere(
          (surface) => surface.id == _activeSurfaceId,
          orElse: () => scene.surfaces.first,
        );
        final selectedProductId = _selectedProductId(
          scene.id,
          activeSurface.id,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeading(
                    title: 'شبیه‌ساز',
                    subtitle: 'محصولات علاقه‌مندی را در فضای واقعی ببینید.',
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: SegmentedButton<SimulatorEnvironment>(
                      segments: const [
                        ButtonSegment(
                          value: SimulatorEnvironment.bathroom,
                          label: Text('سرویس بهداشتی'),
                        ),
                        ButtonSegment(
                          value: SimulatorEnvironment.backsplash,
                          label: Text('بین کابینت'),
                        ),
                      ],
                      selected: {_environment},
                      showSelectedIcon: false,
                      onSelectionChanged: (selection) =>
                          _selectEnvironment(selection.first),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _SceneViewer(
                    scene: scene,
                    sceneIndex: _sceneIndex,
                    products: catalog.products,
                    selectedProductIdFor: (surfaceId) =>
                        _selectedProductId(scene.id, surfaceId),
                    onPrevious: () => _moveScene(-1),
                    onNext: () => _moveScene(1),
                  ),
                  const SizedBox(height: 18),
                  if (_environment == SimulatorEnvironment.bathroom)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      children: [
                        for (final surface in scene.surfaces)
                          ChoiceChip(
                            label: Text(surface.label),
                            selected: activeSurface.id == surface.id,
                            onSelected: (_) => _selectSurface(surface.id),
                          ),
                      ],
                    )
                  else
                    Center(
                      child: Chip(
                        avatar: const Icon(Icons.grid_on_outlined, size: 18),
                        label: Text(activeSurface.label),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SectionHeading(
                    title: 'انتخاب محصول برای ${activeSurface.label}',
                    subtitle:
                        'فقط محصولات ذخیره‌شده در علاقه‌مندی‌ها نمایش داده می‌شوند.',
                  ),
                  const SizedBox(height: 12),
                  if (favorites.isEmpty)
                    const _EmptyFavorites()
                  else
                    SizedBox(
                      height: 154,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: favorites.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final product = favorites[index];
                          final id = product.id!;
                          return _FavoriteProductCard(
                            key: ValueKey('simulator-product-$id'),
                            product: product,
                            selected: selectedProductId == id,
                            onTap: () => _selectProduct(activeSurface.id, id),
                          );
                        },
                      ),
                    ),
                  if (selectedProductId != null &&
                      !favorites.any(
                        (product) => product.id == selectedProductId,
                      ))
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'محصول انتخاب‌شده دیگر در علاقه‌مندی‌ها نیست.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SceneViewer extends StatelessWidget {
  const _SceneViewer({
    required this.scene,
    required this.sceneIndex,
    required this.products,
    required this.selectedProductIdFor,
    required this.onPrevious,
    required this.onNext,
  });

  final SimulatorScene scene;
  final int sceneIndex;
  final List<Product> products;
  final int? Function(String surfaceId) selectedProductIdFor;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final imageWidth = math.min(
              constraints.maxWidth,
              540 * scene.aspectRatio,
            );
            final imageHeight = imageWidth / scene.aspectRatio;
            return Center(
              child: SizedBox(
                width: imageWidth,
                height: imageHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        scene.imageAsset,
                        key: ValueKey('simulator-scene-${scene.id}'),
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(
                              color: Color(0xFFE7E0D9),
                              child: Center(
                                child: Text('تصویر محیط بارگذاری نشد.'),
                              ),
                            ),
                      ),
                      for (final surface in scene.surfaces)
                        if (selectedProductIdFor(surface.id) case final int id)
                          for (final product in products)
                            if (product.id == id)
                              TileSurfaceOverlay(
                                key: ValueKey(
                                  'simulator-overlay-${scene.id}-${surface.id}',
                                ),
                                scene: scene,
                                surface: surface,
                                product: product,
                              ),
                      Positioned(
                        left: 10,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _SceneArrow(
                            tooltip: 'تصویر قبلی',
                            icon: Icons.chevron_left_rounded,
                            onPressed: onPrevious,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: _SceneArrow(
                            tooltip: 'تصویر بعدی',
                            icon: Icons.chevron_right_rounded,
                            onPressed: onNext,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'تصویر ${PersianFormat.integer(sceneIndex + 1)} از '
          '${PersianFormat.integer(SimulatorScene.forEnvironment(scene.environment).length)}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _SceneArrow extends StatelessWidget {
  const _SceneArrow({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.42),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: Colors.white,
        icon: Icon(icon),
      ),
    );
  }
}

class _FavoriteProductCard extends StatelessWidget {
  const _FavoriteProductCard({
    required this.product,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Product product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 184,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: selected ? colorScheme.primaryContainer : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: ProductImage(
                      imagePath: product.imagePath,
                      placeholderIcon: Icons.grid_on_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${PersianFormat.integer(product.widthCm)} × '
                        '${PersianFormat.integer(product.heightCm)} سانتی‌متر',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.add_circle_outline,
                        size: 18,
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              Icons.favorite_border,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'هنوز محصولی به علاقه‌مندی‌ها اضافه نشده است.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'از نمایشگاه یک محصول را به علاقه‌مندی‌ها اضافه کنید تا اینجا ببینید.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
