import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';
import 'home_view.dart';
import 'product_card.dart';

/// شاشة المخزون للمدير: إحصائيات + فحص المخزن + قائمة المنتجات.
class AdminInventoryView extends StatelessWidget {
  final StoreStats? stats;
  final List<ProductModel> allProducts;
  final List<ProductModel> visibleProducts;
  final Map<int, ProductRating> ratings;
  final bool lowStockOnly;
  final VoidCallback onToggleLowStock;
  final ProductCategory selectedCategory;
  final ValueChanged<ProductCategory> onSelectCategory;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final Future<void> Function() onRefresh;
  final ValueChanged<ProductModel> onOpen;
  final ValueChanged<ProductModel> onEdit;
  final ValueChanged<ProductModel> onDelete;

  const AdminInventoryView({
    super.key,
    required this.stats,
    required this.allProducts,
    required this.visibleProducts,
    required this.ratings,
    required this.lowStockOnly,
    required this.onToggleLowStock,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.searchController,
    required this.onSearch,
    required this.onRefresh,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final totalUnits = allProducts.fold<int>(0, (sum, p) => sum + p.quantity);
    final lowStockCount = allProducts.where((p) => p.quantity <= 5).length;
    final s = stats;

    return RefreshIndicator(
      color: AppTheme.ink,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnkerWordmark(size: 21),
                Text('لوحة المدير', style: TextStyle(color: AppTheme.muted, fontSize: 14)),
              ],
            ),
          ),
          if (s != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.ink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('المبيعات', style: TextStyle(color: Color(0xFFBDBDBA), fontSize: 13)),
                    PriceText(s.totalRevenue, size: 30, color: Colors.white),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _stat('${s.productsCount}', 'منتجات'),
                        _stat('${s.ordersCount}', 'طلبات'),
                        _stat('${s.reviewsCount}', 'تقييمات'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
            decoration: AppTheme.card(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'إجمالي الوحدات: $totalUnits\nمنخفض (5 أو أقل): $lowStockCount',
                    style: const TextStyle(fontSize: 13, height: 1.6),
                  ),
                ),
                TextButton(
                  onPressed: onToggleLowStock,
                  child: Text(lowStockOnly ? 'عرض الكل' : 'المنخفض فقط'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchField(controller: searchController, onChanged: onSearch),
          ),
          CategoryTiles(selected: selectedCategory, onSelect: onSelectCategory),
          const SizedBox(height: 14),
          if (visibleProducts.isEmpty)
            const EmptyState(
              icon: Icons.inventory_2_outlined,
              text: 'لا توجد منتجات مطابقة في المخزن حالياً',
            )
          else
            ...visibleProducts.map(_buildRow),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600),
            ),
            Text(label, style: const TextStyle(color: Color(0xFFBDBDBA), fontSize: 12.5)),
          ],
        ),
      );

  Widget _buildRow(ProductModel p) {
    final rating = ratings[p.id];
    final lowStock = p.quantity <= 5;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: AppTheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          side: const BorderSide(color: AppTheme.border),
        ),
        child: InkWell(
          onTap: () => onOpen(p),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 88,
                    height: 96,
                    child: ProductImage(p.imagePath, padding: 8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, height: 1.35, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriceText(p.finalPrice, size: 15),
                          if (p.hasDiscount) ...[
                            PriceText(p.price, size: 12, color: AppTheme.muted, crossed: true),
                            DiscountBadge(p.discountPercent),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.isAvailable ? 'المخزن: ${p.quantity}' : 'نفدت الكمية من المخزن',
                        style: TextStyle(
                          color: lowStock ? AppTheme.danger : AppTheme.success,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (rating != null)
                        Text(
                          'التقييم: ${rating.average.toStringAsFixed(1)} (${rating.count})',
                          style: const TextStyle(color: AppTheme.muted, fontSize: 12.5),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      onPressed: () => onEdit(p),
                      icon: const Icon(Icons.edit_outlined, size: 21),
                      tooltip: 'تعديل السعر والعرض والمخزون',
                    ),
                    IconButton(
                      onPressed: () => onDelete(p),
                      icon: const Icon(Icons.delete_outline, size: 21, color: AppTheme.danger),
                      tooltip: 'حذف المنتج',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
