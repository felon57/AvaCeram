import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/app_messages.dart';
import '../../../core/errors/app_result.dart';
import '../../../core/localization/persian_format.dart';
import '../../../core/providers/bookmark_provider.dart';
import '../providers/calculation_provider.dart';
import '../../../core/providers/catalog_provider.dart';
import '../../../domain/models/calculation_line.dart';
import '../../../domain/models/product.dart';
import '../../../domain/usecases/calculation_summarizer.dart';
import '../../../shared/widgets/app_error_text.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/section_heading.dart';

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer3<CatalogProvider, BookmarkProvider, CalculationProvider>(
      builder: (context, catalog, bookmarks, calculation, _) {
        final products = catalog.products
            .where(
              (product) =>
                  product.id != null && bookmarks.isBookmarked(product.id!),
            )
            .toList();
        final lines = <CalculationLine>[];
        final errors = <int, String>{};
        for (final product in products) {
          final result = calculation.lineFor(product);
          switch (result) {
            case AppFailure<CalculationLine?>(:final error):
              if (product.id != null) {
                errors[product.id!] =
                    AppMessages.lookup(error.messageKey) ??
                    'مساحت واردشده معتبر نیست.';
              }
            case AppSuccess<CalculationLine?>(:final value):
              if (value != null) lines.add(value);
          }
        }
        final summaryResult = CalculationSummarizer.summarize(lines);
        final summary = lines.isEmpty
            ? null
            : switch (summaryResult) {
                AppSuccess<CalculationSummary>(:final value) => value,
                AppFailure<CalculationSummary>() => null,
              };
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            SectionHeading(
              title: 'محاسبه و پیش‌فاکتور',
              subtitle:
                  'مساحت موردنیاز را وارد کنید تا تعداد کاشی و مبلغ محاسبه شود.',
              trailing: bookmarks.productIds.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'حذف همه علاقه‌مندی‌ها',
                      onPressed: () => _confirmClearBookmarks(context),
                      icon: const Icon(Icons.delete_sweep_outlined),
                    ),
            ),
            const SizedBox(height: 18),
            if (catalog.error != null) AppErrorText(error: catalog.error),
            if (products.isEmpty)
              const _EmptyCalculation()
            else ...[
              ...products.map(
                (product) => _CalculationProductCard(
                  key: ValueKey(product.id),
                  product: product,
                  area: product.id == null
                      ? ''
                      : calculation.areaFor(product.id!),
                  error: product.id == null ? null : errors[product.id!],
                  line: lines
                      .where((line) => line.productId == product.id)
                      .firstOrNull,
                  onChanged: product.id == null
                      ? null
                      : (value) => calculation.setArea(product.id!, value),
                ),
              ),
              const SizedBox(height: 12),
              _CalculationSummaryCard(
                summary: summary,
                onPreview: summary == null
                    ? null
                    : () => _showPreview(context, products, lines, summary),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _confirmClearBookmarks(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف همه علاقه‌مندی‌ها'),
        content: const Text('همه محصولات علاقه‌مند حذف شوند؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف همه'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await context.read<BookmarkProvider>().clearAll();
    if (!context.mounted) return;
    switch (result) {
      case AppFailure<void>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppMessages.lookup(error.messageKey) ??
                  'حذف علاقه‌مندی‌ها ناموفق بود.',
            ),
          ),
        );
      case AppSuccess<void>():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('همه علاقه‌مندی‌ها حذف شدند.')),
        );
    }
  }

  Future<void> _showPreview(
    BuildContext context,
    List<Product> products,
    List<CalculationLine> lines,
    CalculationSummary summary,
  ) async {
    final productsById = {
      for (final product in products)
        if (product.id != null) product.id!: product,
    };
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('پیش‌نمایش پیش‌فاکتور'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final line in lines)
                  _InvoiceProductCard(
                    product: productsById[line.productId]!,
                    line: line,
                  ),
                Card(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'جمع کل پیش‌فاکتور',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _InvoiceMetric(
                          label: 'مساحت تحویلی',
                          value:
                              '${PersianFormat.areaSquareMeters(summary.suppliedAreaSquareCentimeters)} m²',
                        ),
                        const Divider(height: 20),
                        _InvoiceMetric(
                          label: 'مبلغ کل',
                          value:
                              '${PersianFormat.integer(summary.totalPriceToman)} تومان',
                          emphasized: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }
}

class _InvoiceProductCard extends StatelessWidget {
  const _InvoiceProductCard({required this.product, required this.line});

  final Product product;
  final CalculationLine line;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(product.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '${PersianFormat.integer(product.widthCm)} × '
            '${PersianFormat.integer(product.heightCm)} سانتی‌متر · '
            '${product.surfaceType}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: 20),
          _InvoiceMetric(
            label: 'مساحت درخواستی',
            value:
                '${PersianFormat.areaSquareMeters(line.requestedAreaHundredths * 100)} m²',
          ),
          const SizedBox(height: 8),
          _InvoiceMetric(
            label: 'تعداد کاشی',
            value: '${PersianFormat.integer(line.tileCount)} کاشی',
          ),
          const SizedBox(height: 8),
          _InvoiceMetric(
            label: 'قیمت هر m²',
            value:
                '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان',
          ),
          const SizedBox(height: 8),
          _InvoiceMetric(
            label: 'جمع محصول',
            value: '${PersianFormat.integer(line.linePriceToman)} تومان',
            emphasized: true,
          ),
        ],
      ),
    ),
  );
}

class _InvoiceMetric extends StatelessWidget {
  const _InvoiceMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      const SizedBox(width: 12),
      Text(
        value,
        style: emphasized
            ? TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              )
            : null,
      ),
    ],
  );
}

class _CalculationProductCard extends StatelessWidget {
  const _CalculationProductCard({
    super.key,
    required this.product,
    required this.area,
    required this.error,
    required this.line,
    required this.onChanged,
  });

  final Product product;
  final String area;
  final String? error;
  final CalculationLine? line;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: ProductImage(imagePath: product.imagePath),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${PersianFormat.integer(product.widthCm)} × '
                        '${PersianFormat.integer(product.heightCm)} سانتی‌متر · '
                        '${product.surfaceType}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: area,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'مساحت موردنیاز (مترمربع)',
                hintText: 'مثلاً ۱۲٫۵',
                errorText: error,
                suffixText: 'م²',
              ),
            ),
            if (line != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 8,
                  children: [
                    Text('${PersianFormat.integer(line!.tileCount)} کاشی'),
                    Text(
                      '${PersianFormat.areaSquareMeters(line!.suppliedAreaSquareCentimeters)} م² تحویلی',
                    ),
                    Text(
                      '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان/مترمربع',
                    ),
                    Text(
                      '${PersianFormat.integer(line!.linePriceToman)} تومان',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalculationSummaryCard extends StatelessWidget {
  const _CalculationSummaryCard({
    required this.summary,
    required this.onPreview,
  });

  final CalculationSummary? summary;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(
        context,
      ).colorScheme.primaryContainer.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('جمع سفارش', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(
              summary == null
                  ? 'برای شروع، مساحت محصولات را وارد کنید.'
                  : '${PersianFormat.integer(summary!.validLineCount)} محصول · '
                        '${PersianFormat.areaSquareMeters(summary!.suppliedAreaSquareCentimeters)} مترمربع تحویلی',
            ),
            if (summary != null) ...[
              const SizedBox(height: 6),
              Text(
                '${PersianFormat.integer(summary!.totalPriceToman)} تومان',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onPreview,
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('پیش‌نمایش پیش‌فاکتور'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCalculation extends StatelessWidget {
  const _EmptyCalculation();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 52),
    child: Column(
      children: [
        const Icon(Icons.calculate_outlined, size: 44),
        const SizedBox(height: 12),
        const Text('ظاهرا به چیزی علاقه نداشتی', textAlign: TextAlign.center),
      ],
    ),
  );
}
