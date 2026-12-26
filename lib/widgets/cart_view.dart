import 'package:flutter/material.dart';
import '../models/cart_order_models.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

/// تبويب السلة: المنتجات والكميات + ملخص الطلب + زر الانتقال لصفحة إتمام الطلب.
class CartView extends StatelessWidget {
  final List<CartItemModel> cart;
  final double total;
  final ValueChanged<CartItemModel> onIncrease;
  final ValueChanged<CartItemModel> onDecrease;
  final ValueChanged<CartItemModel> onRemove;
  final VoidCallback onClear;
  final VoidCallback onBrowse;
  final VoidCallback onCheckout;

  const CartView({
    super.key,
    required this.cart,
    required this.total,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    required this.onClear,
    required this.onBrowse,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return Column(
        children: [
          const TabHeader(title: 'سلة المشتريات'),
          Expanded(
            child: EmptyState(
              icon: Icons.shopping_bag_outlined,
              text: 'السلة فارغة حالياً، أضف منتجات أولاً',
              buttonText: 'تصفّح المنتجات',
              onPressed: onBrowse,
            ),
          ),
        ],
      );
    }

    final itemsCount = cart.fold<int>(0, (sum, i) => sum + i.selectedQuantity);
    return Column(
      children: [
        TabHeader(
          title: 'سلة المشتريات ($itemsCount)',
          trailing: TextButton(onPressed: onClear, child: const Text('إفراغ')),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              ...cart.map(_buildItem),
              const SizedBox(height: 10),
              OrderSummary(cart),
            ],
          ),
        ),
        TotalBar(total: total, buttonText: 'إتمام الطلب', onPressed: onCheckout),
      ],
    );
  }

  Widget _buildItem(CartItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: AppTheme.card(),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 84,
              height: 84,
              child: ProductImage(item.product.imagePath, padding: 8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, height: 1.35, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: 'حذف من السلة',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.delete_outline, size: 20, color: AppTheme.muted),
                      onPressed: () => onRemove(item),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: PriceText(item.product.finalPrice, size: 15),
                      ),
                    ),
                    QuantityStepper(
                      value: item.selectedQuantity,
                      size: 38,
                      onMinus: () => onDecrease(item),
                      onPlus: () => onIncrease(item),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ملخص الطلب: كل منتج مع كميته وسعره.
class OrderSummary extends StatelessWidget {
  final List<CartItemModel> cart;

  const OrderSummary(this.cart, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ملخص الطلب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ...cart.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.product.name} × ${item.selectedQuantity}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13.5),
                  ),
                ),
                const SizedBox(width: 12),
                PriceText(item.subtotal, size: 13.5),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// الشريط السفلي في السلة وإتمام الطلب: الإجمالي + الزر.
class TotalBar extends StatelessWidget {
  final double total;
  final String buttonText;
  final VoidCallback? onPressed;
  final bool isLoading;

  const TotalBar({
    super.key,
    required this.total,
    required this.buttonText,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'الإجمالي النهائي',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              PriceText(total, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: isLoading ? null : onPressed,
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(buttonText),
                      const SizedBox(width: 10),
                      const Icon(Icons.arrow_forward, size: 19),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
