import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/catalog_options.dart';
import '../../../core/errors/app_result.dart';
import '../../../core/localization/app_messages.dart';
import '../../../core/localization/number_normalizer.dart';
import '../../../core/localization/persian_format.dart';
import '../../../core/providers/catalog_provider.dart';
import '../providers/management_provider.dart';
import '../../../domain/models/product.dart';
import '../../../domain/usecases/integer_parser.dart';
import '../../../shared/widgets/app_error_text.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/section_heading.dart';

class ManagementScreen extends StatelessWidget {
  const ManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<CatalogProvider, ManagementProvider>(
      builder: (context, catalog, management, _) {
        final query = management.query.trim().toLowerCase();
        final products = catalog.products
            .where(
              (product) =>
                  query.isEmpty ||
                  product.name.toLowerCase().contains(query) ||
                  product.brand.toLowerCase().contains(query) ||
                  product.category.toLowerCase().contains(query),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            SectionHeading(
              title: 'مدیریت محصولات',
              subtitle: 'افزودن و به‌روزرسانی کاتالوگ آوا سرام',
              trailing: IconButton.filled(
                tooltip: 'افزودن محصول',
                onPressed: () => _editProduct(context),
                icon: const Icon(Icons.add),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: management.setQuery,
              decoration: InputDecoration(
                hintText: 'جست‌وجوی نام، برند یا دسته‌بندی',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: management.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'پاک‌کردن جست‌وجو',
                        onPressed: () => management.setQuery(''),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            AppErrorText(error: catalog.error),
            if (catalog.isLoading && !catalog.hasLoaded)
              const Center(child: CircularProgressIndicator())
            else if (products.isEmpty)
              _EmptyManagement(hasQuery: query.isNotEmpty)
            else
              ...products.map(
                (product) => _ManagementProductTile(
                  product: product,
                  onEdit: () => _editProduct(context, product),
                  onDelete: () => _confirmDelete(context, product),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _editProduct(BuildContext context, [Product? product]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ProductEditor(product: product),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف محصول'),
        content: Text(
          '«${product.name}» از کاتالوگ حذف شود؟ این کار برگشت‌پذیر نیست.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف محصول'),
          ),
        ],
      ),
    );
    if (confirmed != true || product.id == null || !context.mounted) return;
    final result = await context.read<CatalogProvider>().delete(product.id!);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case AppFailure<void>(:final error):
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
      case AppSuccess<void>(:final warnings):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              warnings.isEmpty
                  ? 'محصول حذف شد.'
                  : 'محصول حذف شد؛ پاک‌سازی تصویر نیاز به بررسی دارد.',
            ),
          ),
        );
    }
  }
}

class _EmptyManagement extends StatelessWidget {
  const _EmptyManagement({required this.hasQuery});

  final bool hasQuery;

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
        Text(hasQuery ? 'محصولی پیدا نشد.' : 'کاتالوگ شما هنوز خالی است.'),
        if (!hasQuery)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.add),
              label: const Text('از دکمهٔ افزودن شروع کنید'),
            ),
          ),
      ],
    ),
  );
}

class _ManagementProductTile extends StatelessWidget {
  const _ManagementProductTile({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 58,
          height: 58,
          child: ProductImage(imagePath: product.imagePath),
        ),
      ),
      title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          '${product.brand} · ${product.category}\n'
          '${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان / مترمربع',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      isThreeLine: true,
      trailing: PopupMenuButton<String>(
        tooltip: 'عملیات محصول',
        onSelected: (action) => action == 'edit' ? onEdit() : onDelete(),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('ویرایش')),
          PopupMenuItem(value: 'delete', child: Text('حذف')),
        ],
      ),
      onTap: onEdit,
    ),
  );
}

class _ProductEditor extends StatefulWidget {
  const _ProductEditor({this.product});

  final Product? product;

  @override
  State<_ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<_ProductEditor> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _width;
  late final TextEditingController _height;
  late final TextEditingController _price;
  late final TextEditingController _brand;
  late final TextEditingController _faces;
  late final TextEditingController _surface;
  late final TextEditingController _color;
  String? _colorHex;
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  bool _isSaving = false;
  String? _imageError;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _category = TextEditingController(text: product?.category ?? '');
    _width = TextEditingController(text: product?.widthCm.toString() ?? '');
    _height = TextEditingController(text: product?.heightCm.toString() ?? '');
    _price = TextEditingController(
      text: product == null
          ? ''
          : PersianFormat.integer(product.pricePerSquareMeterToman),
    );
    _brand = TextEditingController(text: product?.brand ?? '');
    _faces = TextEditingController(text: product?.faces.toString() ?? '');
    _surface = TextEditingController(text: product?.surfaceType ?? '');
    _color = TextEditingController(text: product?.colorName ?? '');
    _colorHex = product?.colorHex;
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _width.dispose();
    _height.dispose();
    _price.dispose();
    _brand.dispose();
    _faces.dispose();
    _surface.dispose();
    _color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 780),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? 'ویرایش محصول' : 'افزودن محصول',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _ImagePickerField(
                      product: widget.product,
                      bytes: _imageBytes,
                      onPick: _pickImage,
                    ),
                    if (_imageError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _imageError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    _textField(_name, 'نام محصول', required: true),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _textField(
                            _category,
                            'دسته‌بندی',
                            required: true,
                            suggestions: CatalogOptions.categories,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _textField(_brand, 'برند', required: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _textField(
                            _width,
                            'عرض (سانتی‌متر)',
                            required: true,
                            numeric: true,
                            positive: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _textField(
                            _height,
                            'طول (سانتی‌متر)',
                            required: true,
                            numeric: true,
                            positive: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _textField(
                      _price,
                      'قیمت هر مترمربع (تومان)',
                      required: true,
                      numeric: true,
                      groupedThousands: true,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _textField(
                            _faces,
                            'تعداد فیس',
                            required: true,
                            numeric: true,
                            positive: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _textField(
                            _surface,
                            'نوع سطح',
                            required: true,
                            suggestions: CatalogOptions.surfaces,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _colorField(),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text('انصراف'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('ذخیره محصول'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
    bool positive = false,
    bool groupedThousands = false,
    List<String> suggestions = const [],
  }) {
    final field = TextFormField(
      key: groupedThousands ? const ValueKey('product-price-input') : null,
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      inputFormatters: groupedThousands
          ? const [_GroupedPriceInputFormatter()]
          : null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: suggestions.isEmpty
            ? null
            : PopupMenuButton<String>(
                tooltip: 'انتخاب گزینه',
                icon: const Icon(Icons.arrow_drop_down),
                onSelected: (value) => controller.text = value,
                itemBuilder: (_) => suggestions
                    .map(
                      (value) =>
                          PopupMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
              ),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'این فیلد الزامی است.';
        }
        if (numeric && value != null && value.trim().isNotEmpty) {
          final parsed = _parseIntegerField(
            value,
            field: label,
            groupedThousands: groupedThousands,
          );
          switch (parsed) {
            case AppFailure<int>():
              return AppMessages.lookup('number.invalid_integer');
            case AppSuccess<int>(:final value):
              if (positive && value == 0) {
                return 'مقدار باید بیشتر از صفر باشد.';
              }
          }
        }
        return null;
      },
    );
    return field;
  }

  Widget _colorField() {
    return TextFormField(
      controller: _color,
      decoration: InputDecoration(
        labelText: 'نام رنگ',
        suffixIcon: PopupMenuButton<String>(
          tooltip: 'انتخاب رنگ',
          icon: const Icon(Icons.palette_outlined),
          onSelected: (name) {
            _color.text = name;
            _colorHex = CatalogOptions.colors[name];
            setState(() {});
          },
          itemBuilder: (_) => CatalogOptions.colors.entries
              .map(
                (entry) => PopupMenuItem(
                  value: entry.key,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 10,
                        backgroundColor: Color(
                          int.parse(entry.value.substring(1), radix: 16) +
                              0xFF000000,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(entry.key),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'نام رنگ الزامی است.' : null,
      onChanged: (_) => _colorHex = null,
    );
  }

  Future<void> _pickImage() async {
    final selected = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2400,
      imageQuality: 88,
    );
    if (selected == null) return;
    final bytes = await selected.readAsBytes();
    if (!mounted) return;
    setState(() {
      _selectedImage = selected;
      _imageBytes = bytes;
      _imageError = null;
    });
  }

  Future<void> _save() async {
    final fieldsAreValid = _formKey.currentState!.validate();
    if (!_isEditing && (_selectedImage == null || _imageBytes == null)) {
      setState(() => _imageError = 'برای محصول یک تصویر انتخاب کنید.');
    } else {
      setState(() => _imageError = null);
    }
    if (!fieldsAreValid || _imageError != null) return;
    setState(() {
      _isSaving = true;
    });
    final previous = widget.product;
    final width = _parsedValue(_width, 'width');
    final height = _parsedValue(_height, 'height');
    final price = _parsedValue(_price, 'price');
    final faces = _parsedValue(_faces, 'faces');
    if ([width, height, price, faces].any((value) => value == null)) {
      setState(() => _isSaving = false);
      return;
    }
    final colorName = _color.text.trim();
    final colorHex =
        _colorHex ??
        CatalogOptions.colors[colorName] ??
        (colorName == previous?.colorName ? previous!.colorHex : '#999999');
    final product = Product(
      id: previous?.id,
      name: _name.text.trim(),
      category: _category.text.trim(),
      widthCm: width!,
      heightCm: height!,
      pricePerSquareMeterToman: price!,
      brand: _brand.text.trim(),
      faces: faces!,
      surfaceType: _surface.text.trim(),
      colorName: colorName,
      colorHex: colorHex,
      imagePath: previous?.imagePath ?? _selectedImage?.path ?? '',
      createdAt: previous?.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
    final catalog = context.read<CatalogProvider>();
    final result = _isEditing
        ? await catalog.update(
            product,
            imageSourcePath: _selectedImage?.path,
            imageBytes: _imageBytes,
            imageMimeType: _selectedImage?.mimeType,
          )
        : await catalog.create(
            product,
            imageSourcePath: _selectedImage!.path,
            imageBytes: _imageBytes,
            imageMimeType: _selectedImage!.mimeType,
          );
    if (!mounted) return;
    setState(() => _isSaving = false);
    switch (result) {
      case AppFailure<Product>(:final error):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage(error))));
      case AppSuccess<Product>():
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'محصول به‌روز شد.' : 'محصول افزوده شد.'),
          ),
        );
    }
  }

  int? _parsedValue(TextEditingController controller, String field) {
    final result = _parseIntegerField(
      controller.text,
      field: field,
      groupedThousands: field == 'price',
    );
    return switch (result) {
      AppSuccess<int>(:final value) => value,
      AppFailure<int>() => null,
    };
  }
}

AppResult<int> _parseIntegerField(
  String input, {
  required String field,
  bool groupedThousands = false,
}) {
  final value = groupedThousands
      ? input.replaceAll(RegExp(r'[٬,،]'), '')
      : input;
  return IntegerParser.parseNonNegative(value, field: field);
}

class _GroupedPriceInputFormatter extends TextInputFormatter {
  const _GroupedPriceInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final input = newValue.text.replaceAll(RegExp(r'[٬,،]'), '');
    final normalized = NumberNormalizer.normalize(input);
    if (normalized == null || !RegExp(r'^\d*$').hasMatch(normalized)) {
      return oldValue;
    }

    final grouped = StringBuffer();
    for (var index = 0; index < normalized.length; index++) {
      if (index > 0 && (normalized.length - index) % 3 == 0) {
        grouped.write('٬');
      }
      grouped.write(normalized[index]);
    }
    final formatted = PersianFormat.localizeDigits(grouped.toString());
    final digitsBeforeCursor = newValue.text
        .substring(
          0,
          newValue.selection.extentOffset.clamp(0, newValue.text.length),
        )
        .replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '')
        .length;
    var cursor = 0;
    var digitCount = 0;
    while (cursor < formatted.length && digitCount < digitsBeforeCursor) {
      if (RegExp(r'[۰-۹]').hasMatch(formatted[cursor])) digitCount++;
      cursor++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

class _ImagePickerField extends StatelessWidget {
  const _ImagePickerField({
    required this.product,
    required this.bytes,
    required this.onPick,
  });

  final Product? product;
  final Uint8List? bytes;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPick,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (bytes != null)
            Image.memory(bytes!, fit: BoxFit.cover)
          else if (product != null)
            ProductImage(imagePath: product!.imagePath),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.black.withValues(alpha: 0.55),
              child: const Text(
                'انتخاب یا تغییر تصویر محصول',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
