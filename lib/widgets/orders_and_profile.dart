import 'package:flutter/material.dart';
import '../models/cart_order_models.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

class OrderCard extends StatelessWidget {
  final OrderRecordModel order;

  const OrderCard(this.order, {super.key});

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 16, color: AppTheme.muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'طلب رقم ${order.id ?? ''} • ${order.customerName}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 10),
              PriceText(order.totalAmount, size: 16),
            ],
          ),
          _line(Icons.inventory_2_outlined, order.itemsSummary),
          _line(Icons.local_shipping_outlined, 'الاستلام: ${order.deliveryMethod.labelAr}'),
          _line(Icons.payments_outlined, 'الدفع: ${order.paymentMethod.labelAr}'),
          if (order.deliveryAddress.isNotEmpty)
            _line(Icons.location_on_outlined, 'العنوان: ${order.deliveryAddress}'),
          _line(Icons.schedule, order.createdAt),
        ],
      ),
    );
  }
}

/// تبويب الطلبات عند المدير.
class OrdersView extends StatelessWidget {
  final List<OrderRecordModel> orders;
  final Future<void> Function() onRefresh;

  const OrdersView({super.key, required this.orders, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabHeader(title: 'سجل طلبات الزبائن'),
        Expanded(
          child: RefreshIndicator(
            color: AppTheme.ink,
            onRefresh: onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: orders.isEmpty
                  ? const [
                      EmptyState(
                        icon: Icons.receipt_long_outlined,
                        text: 'لا توجد طلبات مسجلة حتى الآن',
                      ),
                    ]
                  : orders.map(OrderCard.new).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

/// تبويب حسابي: بيانات المستخدم + طلباته + تسجيل الخروج.
class ProfileView extends StatelessWidget {
  final UserModel user;
  final List<OrderRecordModel> orders;
  final VoidCallback onLogout;

  const ProfileView({
    super.key,
    required this.user,
    required this.orders,
    required this.onLogout,
  });

  Widget _info(IconData icon, String title, String subtitle) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.card(),
        child: Row(
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: AppTheme.ink,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 12.5)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TabHeader(title: 'حسابي'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _info(Icons.person_outline, user.name, 'الاسم'),
              _info(Icons.email_outlined, user.email, 'البريد الإلكتروني'),
              _info(Icons.verified_user_outlined, user.role.labelAr, 'نوع الحساب'),
              if (!user.isAdmin) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 14, bottom: 10),
                  child: Text(
                    'طلباتي السابقة',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                if (orders.isEmpty)
                  const Text(
                    'لا توجد طلبات مسجلة حتى الآن',
                    style: TextStyle(color: AppTheme.muted),
                  )
                else
                  ...orders.map(OrderCard.new),
              ],
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
