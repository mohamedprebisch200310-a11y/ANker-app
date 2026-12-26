import 'product_model.dart';

enum DeliveryMethod {
  pickup('استلام شخصي من المتجر'),
  delivery('توصيل إلى العنوان');

  final String labelAr;
  const DeliveryMethod(this.labelAr);

  static DeliveryMethod fromString(String? val) {
    return val == 'delivery' ? DeliveryMethod.delivery : DeliveryMethod.pickup;
  }

  String get apiValue => this == DeliveryMethod.delivery ? 'delivery' : 'pickup';
}

enum PaymentMethod {
  cashOnDelivery('الدفع عند الاستلام'),
  card('بطاقة مصرفية / إلكترونية'),
  wallet('محفظة إلكترونية');

  final String labelAr;
  const PaymentMethod(this.labelAr);

  static PaymentMethod fromString(String? val) {
    switch (val) {
      case 'card':
        return PaymentMethod.card;
      case 'wallet':
        return PaymentMethod.wallet;
      default:
        return PaymentMethod.cashOnDelivery;
    }
  }

  String get apiValue {
    switch (this) {
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.wallet:
        return 'wallet';
      case PaymentMethod.cashOnDelivery:
        return 'cash';
    }
  }
}

class CartItemModel {
  final ProductModel product;
  int selectedQuantity;

  CartItemModel({
    required this.product,
    this.selectedQuantity = 1,
  });

  double get subtotal => product.finalPrice * selectedQuantity;
}

class OrderRecordModel {
  final int? id;
  final String customerName;
  final String customerEmail;
  final String itemsSummary;
  final double totalAmount;
  final DeliveryMethod deliveryMethod;
  final PaymentMethod paymentMethod;
  final String deliveryAddress;
  final String createdAt;

  OrderRecordModel({
    this.id,
    required this.customerName,
    required this.customerEmail,
    required this.itemsSummary,
    required this.totalAmount,
    required this.deliveryMethod,
    required this.paymentMethod,
    this.deliveryAddress = '',
    required this.createdAt,
  });

  factory OrderRecordModel.fromMap(Map<String, dynamic> map) {
    return OrderRecordModel(
      id: map['id'] as int?,
      customerName: (map['customer_name'] ?? '') as String,
      customerEmail: (map['customer_email'] ?? '') as String,
      itemsSummary: (map['items_summary'] ?? '') as String,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0.0,
      deliveryMethod: DeliveryMethod.fromString(map['delivery_method'] as String?),
      paymentMethod: PaymentMethod.fromString(map['payment_method'] as String?),
      deliveryAddress: (map['delivery_address'] ?? '') as String,
      createdAt: (map['created_at'] ?? '') as String,
    );
  }
}
