import 'anker_assets.dart';

enum ProductCategory {
  all('all', 'الكل'),
  chargers('chargers', 'الشواحن والطاقة'),
  audio('audio', 'صوتيات Soundcore'),
  cables('cables', 'الكيبلات والموزعات');

  final String value;
  final String labelAr;
  const ProductCategory(this.value, this.labelAr);

  static ProductCategory fromString(String? val) {
    for (final c in ProductCategory.values) {
      if (c.value == val) return c;
    }
    return ProductCategory.chargers;
  }
}

class ProductModel {
  int? _id;
  String _name;
  int _quantity;
  double _price;
  int _discountPercent;
  String _description;
  String _imagePath;
  ProductCategory _category;

  ProductModel({
    int? id,
    required String name,
    required int quantity,
    required double price,
    int discountPercent = 0,
    String description = '',
    String imagePath = AnkerAssets.charger140W,
    ProductCategory category = ProductCategory.chargers,
  })  : _id = id,
        _name = name.trim(),
        _quantity = quantity < 0 ? 0 : quantity,
        _price = price < 0 ? 0.0 : price,
        _discountPercent = discountPercent.clamp(0, 90),
        _description = description.trim(),
        _imagePath = imagePath.trim().isEmpty ? AnkerAssets.charger140W : imagePath.trim(),
        _category = category;

  int? get id => _id;
  String get name => _name;
  int get quantity => _quantity;
  double get price => _price;
  int get discountPercent => _discountPercent;
  String get description => _description;
  String get imagePath => _imagePath;
  ProductCategory get category => _category;

  bool get isAvailable => _quantity > 0;
  bool get hasDiscount => _discountPercent > 0;
  double get finalPrice => _price * (1 - _discountPercent / 100);

  void updateDetails({
    required String name,
    required int quantity,
    required double price,
    int discountPercent = 0,
    String description = '',
    String? imagePath,
    ProductCategory? category,
  }) {
    if (name.trim().isNotEmpty) _name = name.trim();
    _quantity = quantity < 0 ? 0 : quantity;
    _price = price < 0 ? 0.0 : price;
    _discountPercent = discountPercent.clamp(0, 90);
    _description = description.trim();
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      _imagePath = imagePath.trim();
    }
    if (category != null) {
      _category = category;
    }
  }

  void applyOfferAndStock({
    required double price,
    required int discountPercent,
    required int quantity,
  }) {
    if (price >= 0) _price = price;
    _discountPercent = discountPercent.clamp(0, 90);
    if (quantity >= 0) _quantity = quantity;
  }

  Map<String, dynamic> toMap() {
    return {
      if (_id != null) 'id': _id,
      'name': _name,
      'quantity': _quantity,
      'price': _price,
      'discount_percent': _discountPercent,
      'description': _description,
      'image_path': _imagePath,
      'category': _category.value,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (map['discount_percent'] as num?)?.toInt() ?? 0,
      description: (map['description'] ?? '') as String,
      imagePath: (map['image_path'] ?? AnkerAssets.charger140W) as String,
      category: ProductCategory.fromString(map['category'] as String?),
    );
  }
}
