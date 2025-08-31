class Product {
  final int id;
  final String sku;
  final String name;
  final int stock;
  final double price;
  final String? createdAt;
  final String? updatedAt;

  Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.stock,
    required this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      sku: json['sku'] ?? '',
      name: json['name'] ?? '',
      stock: json['stock'] ?? 0,
      price: (json['price'] ?? 0.0).toDouble(),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'stock': stock,
      'price': price,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'sku': sku,
      'name': name,
      'stock': stock,
      'price': price,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    final Map<String, dynamic> data = {};
    
    if (sku.isNotEmpty) data['sku'] = sku;
    if (name.isNotEmpty) data['name'] = name;
    if (stock >= 0) data['stock'] = stock;
    if (price > 0) data['price'] = price;
    
    return data;
  }

  Product copyWith({
    int? id,
    String? sku,
    String? name,
    int? stock,
    double? price,
    String? createdAt,
    String? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product{id: $id, sku: $sku, name: $name, stock: $stock, price: $price}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sku == other.sku &&
          name == other.name &&
          stock == other.stock &&
          price == other.price;

  @override
  int get hashCode =>
      id.hashCode ^
      sku.hashCode ^
      name.hashCode ^
      stock.hashCode ^
      price.hashCode;
}
