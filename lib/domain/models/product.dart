class Product {
  Product({
    this.id,
    required this.name,
    required this.category,
    required this.widthCm,
    required this.heightCm,
    required this.pricePerSquareMeterToman,
    required this.brand,
    required this.faces,
    required this.surfaceType,
    required this.colorName,
    required this.colorHex,
    required this.imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now().toUtc(),
       updatedAt = updatedAt ?? DateTime.now().toUtc();

  final int? id;
  final String name;
  final String category;
  final int widthCm;
  final int heightCm;
  final int pricePerSquareMeterToman;
  final String brand;
  final int faces;
  final String surfaceType;
  final String colorName;
  final String colorHex;
  final String imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product copyWith({
    int? id,
    String? name,
    String? category,
    int? widthCm,
    int? heightCm,
    int? pricePerSquareMeterToman,
    String? brand,
    int? faces,
    String? surfaceType,
    String? colorName,
    String? colorHex,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      pricePerSquareMeterToman:
          pricePerSquareMeterToman ?? this.pricePerSquareMeterToman,
      brand: brand ?? this.brand,
      faces: faces ?? this.faces,
      surfaceType: surfaceType ?? this.surfaceType,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toDatabaseMap() => {
    'name': name,
    'category': category,
    'width_cm': widthCm,
    'height_cm': heightCm,
    'price_per_m2_toman': pricePerSquareMeterToman,
    'brand': brand,
    'faces': faces,
    'surface_type': surfaceType,
    'color_name': colorName,
    'color_hex': colorHex,
    'image_path': imagePath,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
  };

  factory Product.fromDatabaseMap(Map<String, Object?> map) {
    return Product(
      id: map['id']! as int,
      name: map['name']! as String,
      category: map['category']! as String,
      widthCm: map['width_cm']! as int,
      heightCm: map['height_cm']! as int,
      pricePerSquareMeterToman: map['price_per_m2_toman']! as int,
      brand: map['brand']! as String,
      faces: map['faces']! as int,
      surfaceType: map['surface_type']! as String,
      colorName: map['color_name']! as String,
      colorHex: map['color_hex']! as String,
      imagePath: map['image_path']! as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at']! as int,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at']! as int,
        isUtc: true,
      ),
    );
  }
}
