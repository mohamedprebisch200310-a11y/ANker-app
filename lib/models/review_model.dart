/// تقييم زبون لمنتج معيّن (نجوم من 1 إلى 5 + تعليق اختياري).
class ReviewModel {
  final int? _id;
  final int _productId;
  final String _userName;
  final String _userEmail;
  final int _rating;
  final String _comment;
  final String _createdAt;

  ReviewModel({
    int? id,
    required int productId,
    required String userName,
    required String userEmail,
    required int rating,
    String comment = '',
    String createdAt = '',
  })  : _id = id,
        _productId = productId,
        _userName = userName.trim(),
        _userEmail = userEmail.trim().toLowerCase(),
        _rating = rating < 1 ? 1 : (rating > 5 ? 5 : rating),
        _comment = comment.trim(),
        _createdAt = createdAt;

  int? get id => _id;
  int get productId => _productId;
  String get userName => _userName;
  String get userEmail => _userEmail;
  int get rating => _rating;
  String get comment => _comment;
  String get createdAt => _createdAt;

  Map<String, dynamic> toMap() {
    return {
      if (_id != null) 'id': _id,
      'product_id': _productId,
      'user_name': _userName,
      'user_email': _userEmail,
      'rating': _rating,
      'comment': _comment,
      'created_at': _createdAt,
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as int?,
      productId: (map['product_id'] as num).toInt(),
      userName: (map['user_name'] ?? '') as String,
      userEmail: (map['user_email'] ?? '') as String,
      rating: (map['rating'] as num?)?.toInt() ?? 1,
      comment: (map['comment'] ?? '') as String,
      createdAt: (map['created_at'] ?? '') as String,
    );
  }
}

/// ملخص تقييمات منتج: المتوسط وعدد المقيّمين.
class ProductRating {
  final double average;
  final int count;

  const ProductRating(this.average, this.count);
}

/// أرقام لوحة المدير، تُحسب من قاعدة البيانات مباشرة.
class StoreStats {
  final int productsCount;
  final int ordersCount;
  final int lowStockCount;
  final int reviewsCount;
  final double totalRevenue;

  const StoreStats({
    required this.productsCount,
    required this.ordersCount,
    required this.lowStockCount,
    required this.reviewsCount,
    required this.totalRevenue,
  });
}
