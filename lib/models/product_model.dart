class ProductModel {
  final int? id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int currentStock;
  final int minStockLevel;
  final String? barcode;
  final String? qrCode;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    this.id,
    required this.name,
    this.description = '',
    this.category = 'General',
    required this.price,
    required this.currentStock,
    this.minStockLevel = 10,
    this.barcode,
    this.qrCode,
    this.imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'current_stock': currentStock,
      'min_stock_level': minStockLevel,
      'barcode': barcode,
      'qr_code': qrCode,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      price: (map['price'] as num).toDouble(),
      currentStock: map['current_stock'] as int,
      minStockLevel: map['min_stock_level'] as int? ?? 10,
      barcode: map['barcode'] as String?,
      qrCode: map['qr_code'] as String?,
      imageUrl: map['image_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  bool get isLowStock => currentStock <= minStockLevel;

  ProductModel copyWith({
    int? id,
    String? name,
    String? description,
    String? category,
    double? price,
    int? currentStock,
    int? minStockLevel,
    String? barcode,
    String? qrCode,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      currentStock: currentStock ?? this.currentStock,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      barcode: barcode ?? this.barcode,
      qrCode: qrCode ?? this.qrCode,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

