abstract final class AppMessages {
  static const _messages = <String, String>{
    'area.invalid_format': 'مساحت را با حداکثر دو رقم اعشار وارد کنید.',
    'area.must_be_positive': 'مساحت باید بیشتر از صفر باشد.',
    'area.value_out_of_range': 'مقدار مساحت خارج از محدوده قابل محاسبه است.',
    'bookmark.product_not_found': 'محصول موردنظر پیدا نشد.',
    'bookmark.read_failed': 'دریافت فهرست علاقه‌مندی‌ها ناموفق بود.',
    'bookmark.update_failed': 'ذخیره تغییر علاقه‌مندی ناموفق بود.',
    'calculation.invalid_line': 'اطلاعات یکی از ردیف‌های محاسبه معتبر نیست.',
    'calculation.total_out_of_range':
        'مجموع محاسبه خارج از محدوده قابل پشتیبانی است.',
    'calculation.value_out_of_range':
        'نتیجه محاسبه خارج از محدوده قابل پشتیبانی است.',
    'catalog.delete_failed': 'حذف محصول ناموفق بود.',
    'catalog.image_reference_check_failed': 'بررسی تصویر محصول ناموفق بود.',
    'catalog.product_id_required': 'شناسه محصول معتبر نیست.',
    'catalog.product_not_found': 'محصول موردنظر پیدا نشد.',
    'catalog.read_failed': 'دریافت اطلاعات محصولات ناموفق بود.',
    'catalog.save_failed': 'ذخیره محصول ناموفق بود.',
    'catalog.save_failed_image_cleanup_failed':
        'ذخیره محصول انجام نشد و پاک‌سازی تصویر نیز کامل نشد.',
    'catalog.update_failed': 'به‌روزرسانی محصول ناموفق بود.',
    'catalog.update_failed_image_cleanup_failed':
        'به‌روزرسانی محصول انجام نشد و پاک‌سازی تصویر نیز کامل نشد.',
    'image.check_failed': 'بررسی تصویر محصول ناموفق بود.',
    'image.delete_failed': 'پاک‌سازی تصویر محصول کامل نشد.',
    'image.source_missing': 'فایل تصویر انتخاب‌شده در دسترس نیست.',
    'image.storage_unavailable': 'فضای ذخیره‌سازی تصویر در دسترس نیست.',
    'image.store_and_cleanup_failed':
        'ذخیره تصویر ناموفق بود و فایل موقت نیز پاک نشد.',
    'image.store_failed': 'ذخیره تصویر محصول ناموفق بود.',
    'number.invalid_integer': 'یک عدد صحیح معتبر وارد کنید.',
    'number.value_out_of_range':
        'عدد واردشده خارج از محدوده قابل پشتیبانی است.',
    'product.dimensions_must_be_positive':
        'ابعاد محصول باید بیشتر از صفر باشند.',
    'product.price_must_not_be_negative': 'قیمت نمی‌تواند منفی باشد.',
  };

  static String? lookup(String messageKey) => _messages[messageKey];
}
