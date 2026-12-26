import 'package:flutter/material.dart';
import '../models/cart_order_models.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/cart_view.dart';

/// صفحة إتمام الطلب (Checkout): الاستلام + الدفع + الملخص + التأكيد.
/// عند التأكيد يُحفظ الطلب في قاعدة البيانات وتنقص الكمية من المخزون.
class CheckoutPage extends StatefulWidget {
  final UserModel user;
  final List<CartItemModel> cart;

  const CheckoutPage({super.key, required this.user, required this.cart});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _addressCtrl = TextEditingController();
  DeliveryMethod _delivery = DeliveryMethod.pickup;
  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _isSubmitting = false;

  double get _total => widget.cart.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final address = _addressCtrl.text.trim();
    final isDelivery = _delivery == DeliveryMethod.delivery;
    if (isDelivery && address.isEmpty) {
      AppComponents.showMessage(context, 'الرجاء إدخال عنوان التوصيل', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await DatabaseHelper.instance.checkoutCart(
        customer: widget.user,
        cartItems: widget.cart,
        deliveryMethod: _delivery,
        paymentMethod: _payment,
        deliveryAddress: isDelivery ? address : '',
      );
      if (!mounted) return;
      Navigator.pop(context, 'تم تأكيد طلبك (${_delivery.labelAr} - ${_payment.labelAr})');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppComponents.showMessage(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _title('طريقة الاستلام'),
                  ...DeliveryMethod.values.map(_buildDeliveryOption),
                  if (_delivery == DeliveryMethod.delivery)
                    AppTextField(
                      controller: _addressCtrl,
                      hint: 'أدخل عنوان التوصيل ورقم التواصل',
                      icon: Icons.location_on_outlined,
                    ),
                  _title('طريقة الدفع'),
                  AppDropdown<PaymentMethod>(
                    value: _payment,
                    options: {for (final p in PaymentMethod.values) p: p.labelAr},
                    onChanged: (val) => setState(() => _payment = val),
                  ),
                  const SizedBox(height: 22),
                  OrderSummary(widget.cart),
                ],
              ),
            ),
            TotalBar(
              total: _total,
              buttonText: 'تأكيد الطلب',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      );

  Widget _buildDeliveryOption(DeliveryMethod method) {
    final isSelected = method == _delivery;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? AppTheme.ink : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _delivery = method),
          child: Semantics(
            inMutuallyExclusiveGroup: true,
            checked: isSelected,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    method == DeliveryMethod.pickup
                        ? Icons.storefront_outlined
                        : Icons.local_shipping_outlined,
                    size: 21,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(method.labelAr, style: const TextStyle(fontSize: 14.5))),
                  Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    size: 21,
                    color: isSelected ? AppTheme.ink : AppTheme.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
