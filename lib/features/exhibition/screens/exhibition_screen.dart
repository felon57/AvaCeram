import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/catalog_options.dart';
import '../../../core/localization/persian_format.dart';
import '../../../core/providers/bookmark_provider.dart';
import '../../../core/providers/catalog_provider.dart';
import '../providers/exhibition_provider.dart';
import '../../../domain/models/product.dart';
import '../../../shared/widgets/app_error_text.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/section_heading.dart';

class ExhibitionScreen extends StatelessWidget {
  const ExhibitionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<CatalogProvider, BookmarkProvider, ExhibitionProvider>(
      builder: (context, catalog, bookmarks, filters, _) {
        final allProducts = catalog.products;
        final categories = {
          ...CatalogOptions.categories,
          ...allProducts.map((product) => product.category),
        }.toList()..sort();
        final products = allProducts.where((product) {
          return (filters.category == null ||
                  product.category == filters.category) &&
              (filters.color == null || product.colorName == filters.color) &&
              (filters.surface == null ||
                  product.surfaceType == filters.surface) &&
              (filters.widthCm == null || product.widthCm == filters.widthCm) &&
              (filters.heightCm == null ||
                  product.heightCm == filters.heightCm);
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            const SectionHeading(
              title: 'کاشی مناسب فضای شما',
              subtitle: 'کالکشن آوا سرام را ببینید و مقایسه کنید.',
            ),
            const SizedBox(height: 20),
            _CollectionBanner(total: allProducts.length),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'دسته‌بندی‌ها',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showFilters(context, allProducts),
                  icon: const Icon(Icons.tune),
                  label: Text(filters.hasFilters ? 'فیلتر فعال' : 'فیلترها'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(
                    label: 'همه',
                    selected: filters.category == null,
                    onTap: () => filters.setCategory(null),
                  ),
                  ...categories.map(
                    (category) => _CategoryChip(
                      label: category,
                      selected: filters.category == category,
                      onTap: () => filters.setCategory(
                        filters.category == category ? null : category,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(height: 24),
            if (catalog.error != null) ...[
              AppErrorText(error: catalog.error),
              OutlinedButton(
                onPressed: catalog.load,
                child: const Text('تلاش دوباره'),
              ),
            ] else if (catalog.isLoading && !catalog.hasLoaded)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (products.isEmpty)
              _EmptyCatalog(
                filtered: filters.hasFilters,
                onClear: filters.clear,
              )
            else ...[
              SectionHeading(
                title: filters.hasFilters ? 'نتایج فیلتر' : 'محصولات',
                subtitle: '${PersianFormat.integer(products.length)} مدل',
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = (constraints.maxWidth / 250).floor().clamp(
                    1,
                    5,
                  );
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final id = product.id;
                      return _ProductCard(
                        product: product,
                        bookmarked: id != null && bookmarks.isBookmarked(id),
                        onBookmark: id == null
                            ? null
                            : () => bookmarks.setBookmarked(
                                id,
                                !bookmarks.isBookmarked(id),
                              ),
                        onTap: () => _showProductDetails(context, product),
                      );
                    },
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _showFilters(
    BuildContext context,
    List<Product> products,
  ) async {
    final dimensions =
        products
            .map((product) => (product.widthCm, product.heightCm))
            .toSet()
            .toList()
          ..sort((first, second) {
            final widthOrder = first.$1.compareTo(second.$1);
            return widthOrder != 0 ? widthOrder : first.$2.compareTo(second.$2);
          });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Consumer<ExhibitionProvider>(
            builder: (context, filters, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'فیلتر محصولات',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: filters.dimensions,
                  decoration: const InputDecoration(labelText: 'ابعاد'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('همه ابعاد'),
                    ),
                    for (final (width, height) in dimensions)
                      DropdownMenuItem(
                        value: '$width×$height',
                        child: Text(
                          '${PersianFormat.integer(width)} × '
                          '${PersianFormat.integer(height)} سانتی‌متر',
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      filters.setDimensions(null, null);
                      return;
                    }
                    final parts = value.split('×');
                    filters.setDimensions(
                      int.parse(parts.first),
                      int.parse(parts.last),
                    );
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: filters.color,
                  decoration: const InputDecoration(labelText: 'رنگ'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('همه رنگ‌ها'),
                    ),
                    for (final name in CatalogOptions.colors.keys)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: filters.setColor,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: filters.surface,
                  decoration: const InputDecoration(labelText: 'نوع سطح'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('همه سطوح'),
                    ),
                    for (final surface in CatalogOptions.surfaces)
                      DropdownMenuItem(value: surface, child: Text(surface)),
                  ],
                  onChanged: filters.setSurface,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: filters.clear,
                        child: const Text('پاک‌کردن فیلترها'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('نمایش نتایج'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showProductDetails(BuildContext context, Product product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 1.15,
                      child: ProductImage(imagePath: product.imagePath),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'بستن جزئیات',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${product.brand}  •  ${product.category}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        label:
                            '${PersianFormat.integer(product.widthCm)} × '
                            '${PersianFormat.integer(product.heightCm)} سانتی‌متر',
                      ),
                      _InfoChip(label: product.surfaceType),
                      _ColorChip(product: product),
                      _InfoChip(
                        label: '${PersianFormat.integer(product.faces)} فیس',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان / مترمربع',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 18),
                  Consumer<BookmarkProvider>(
                    builder: (context, bookmarks, _) {
                      final isBookmarked =
                          product.id != null &&
                          bookmarks.isBookmarked(product.id!);
                      return Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: product.id == null
                                  ? null
                                  : () => bookmarks.setBookmarked(
                                      product.id!,
                                      !isBookmarked,
                                    ),
                              icon: Icon(
                                isBookmarked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                              label: Text(
                                isBookmarked
                                    ? 'حذف از علاقه‌مندی‌ها'
                                    : 'افزودن به علاقه‌مندی‌ها',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.filledTonal(
                            tooltip: 'اشتراک‌گذاری محصول',
                            onPressed: () => SharePlus.instance.share(
                              ShareParams(
                                text:
                                    '${product.name} - ${product.brand}\n'
                                    '${PersianFormat.integer(product.widthCm)}×'
                                    '${PersianFormat.integer(product.heightCm)} سانتی‌متر، '
                                    '${product.surfaceType}\n'
                                    '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان بر مترمربع',
                              ),
                            ),
                            icon: const Icon(Icons.share_outlined),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionBanner extends StatelessWidget {
  const _CollectionBanner({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'زیبایی ماندگار، انتخاب هوشمندانه',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '${PersianFormat.integer(total)} طرح برای الهام‌بخشیدن به فضای شما',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.grid_view_rounded, size: 38, color: scheme.primary),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.bookmarked,
    required this.onBookmark,
    required this.onTap,
  });

  final Product product;
  final bool bookmarked;
  final VoidCallback? onBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(imagePath: product.imagePath),
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: bookmarked
                            ? 'حذف از علاقه‌مندی‌ها'
                            : 'افزودن به علاقه‌مندی‌ها',
                        onPressed: onBookmark,
                        icon: Icon(
                          bookmarked ? Icons.favorite : Icons.favorite_border,
                          color: bookmarked ? Colors.red.shade700 : null,
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: _InfoChip(label: product.category),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${PersianFormat.integer(product.widthCm)}×'
                    '${PersianFormat.integer(product.heightCm)} سانتی‌متر · '
                    '${product.surfaceType}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    visualDensity: VisualDensity.compact,
    label: Text(label, style: Theme.of(context).textTheme.labelSmall),
    side: BorderSide.none,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
  );
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final hex = product.colorHex;
    final swatch = RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)
        ? Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000)
        : Theme.of(context).colorScheme.outlineVariant;
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: CircleAvatar(
        radius: 9,
        backgroundColor: swatch,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      label: Text(product.colorName),
      side: BorderSide.none,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.filtered, required this.onClear});

  final bool filtered;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      children: [
        Icon(
          Icons.inventory_2_outlined,
          size: 44,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 12),
        Text(
          filtered
              ? 'محصولی با این فیلترها پیدا نشد.'
              : 'هنوز محصولی ثبت نشده است.',
        ),
        if (filtered)
          TextButton(onPressed: onClear, child: const Text('پاک‌کردن فیلترها')),
      ],
    ),
  );
}
