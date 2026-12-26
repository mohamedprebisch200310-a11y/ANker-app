import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

class DiscountBadge extends StatelessWidget {
  final int percent;

  const DiscountBadge(this.percent, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.danger,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '-$percent%',
        textDirection: TextDirection.ltr,
        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// بطاقة المنتج في الشبكة (للزبون).
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final ProductRating? rating;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.rating,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final lowStock = product.quantity <= 5;

    return Material(
      color: AppTheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(product.imagePath),
                  if (product.hasDiscount)
                    PositionedDirectional(
                      top: 10,
                      start: 10,
                      child: DiscountBadge(product.discountPercent),
                    ),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: IconButton(
                      onPressed: onToggleFavorite,
                      tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppTheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: scaler.scale(37),
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.star, size: 15),
                      const SizedBox(width: 3),
                      Text(
                        rating == null
                            ? 'لا تقييمات'
                            : '${rating!.average.toStringAsFixed(1)} (${rating!.count})',
                        style: const TextStyle(color: AppTheme.muted, fontSize: 11.5),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          !product.isAvailable
                              ? 'نفدت الكمية'
                              : (lowStock ? 'باقي ${product.quantity}' : 'متوفر'),
                          textAlign: TextAlign.end,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: lowStock ? AppTheme.danger : AppTheme.success,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: scaler.scale(40),
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PriceText(product.finalPrice, size: 16),
                                if (product.hasDiscount)
                                  PriceText(
                                    product.price,
                                    size: 11.5,
                                    color: AppTheme.muted,
                                    crossed: true,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        IconButton.filled(
                          onPressed: product.isAvailable ? onAddToCart : null,
                          tooltip: 'أضف للسلة',
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.ink,
                            foregroundColor: Colors.white,
                            fixedSize: const Size(40, 40),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شبكة المنتجات المستعملة في الرئيسية والمتجر والمفضلة.
class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final Map<int, ProductRating> ratings;
  final Set<int> favoriteIds;
  final ValueChanged<ProductModel> onOpen;
  final ValueChanged<ProductModel> onToggleFavorite;
  final ValueChanged<ProductModel> onAddToCart;

  const ProductGrid({
    super.key,
    required this.products,
    required this.ratings,
    required this.favoriteIds,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 155 + scaler.scale(130),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: products.length,
        itemBuilder: (_, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            rating: ratings[product.id],
            isFavorite: favoriteIds.contains(product.id),
            onTap: () => onOpen(product),
            onToggleFavorite: () => onToggleFavorite(product),
            onAddToCart: () => onAddToCart(product),
          );
        },
      ),
    );
  }
}
