import '../../core/localization/persian_format.dart';
import '../../domain/models/product.dart';
import 'share_product_platform_stub.dart'
    if (dart.library.io) 'share_product_platform_io.dart'
    if (dart.library.html) 'share_product_platform_web.dart'
    as platform;

Future<void> shareProduct(Product product) async {
  final text =
      'نام محصول : ${product.name}\n'
      'برند : ${product.brand}\n'
      'ابعاد : ${PersianFormat.integer(product.widthCm)}×${PersianFormat.integer(product.heightCm)} سانتی‌متر\n'
      'نوع سطح : ${product.surfaceType}\n'
      'قیمت : ${PersianFormat.integer(product.pricePerSquareMeterToman)} تومان بر مترمربع';
  await platform.shareProduct(text: text, imagePath: product.imagePath);
}
