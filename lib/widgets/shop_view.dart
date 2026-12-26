import 'package:flutter/material.dart';
import '../models/anker_assets.dart';
import '../models/product_model.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

/// قسم داخل المتجر: تصنيف عادي أو قسم العروض.
class ShopSection {
  final String title;
  final String image;
  final bool Function(ProductModel product) matches;

  const ShopSection(this.title, this.image, this.matches);

  static bool _isDiscounted(ProductModel p) => p.hasDiscount;

  static const ShopSection offers =
      ShopSection('العروض', AnkerAssets.charger140W, _isDiscounted);

  static final ShopSection all =
      ShopSection('كل المنتجات', AnkerAssets.aboutSetup, (_) => true);

  static final List<ShopSection> grid = [
    ShopSection(ProductCategory.chargers.labelAr, AnkerAssets.magGoBank,
        (p) => p.category == ProductCategory.chargers),
    ShopSection(ProductCategory.audio.labelAr, AnkerAssets.headphonesSpace,
        (p) => p.category == ProductCategory.audio),
    ShopSection(ProductCategory.cables.labelAr, AnkerAssets.usbHub,
        (p) => p.category == ProductCategory.cables),
    offers,
  ];
}

/// تبويب المتجر: بطاقات الأقسام، وعند الضغط تظهر منتجات القسم.
class ShopView extends StatelessWidget {
  final List<ProductModel> products;
  final ShopSection? section;
  final ValueChanged<ShopSection?> onSelect;
  final Widget Function(List<ProductModel> products) gridBuilder;

  const ShopView({
    super.key,
    required this.products,
    required this.section,
    required this.onSelect,
    required this.gridBuilder,
  });

  int _count(ShopSection s) => products.where(s.matches).length;

  @override
  Widget build(BuildContext context) {
    final current = section;
    if (current != null) {
      return Column(
        children: [
          TabHeader(
            title: current.title,
            leading: IconButton(
              tooltip: 'رجوع إلى الأقسام',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => onSelect(null),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              key: ValueKey(current.title),
              slivers: [gridBuilder(products.where(current.matches).toList())],
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        const TabHeader(title: 'الأقسام'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SizedBox(height: 210, child: _card(ShopSection.all)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 218,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: ShopSection.grid.length,
                itemBuilder: (_, i) => _card(ShopSection.grid[i]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(ShopSection s) {
    return Material(
      color: AppTheme.tile,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InkWell(
        onTap: () => onSelect(s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ProductImage(s.image)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, height: 1.4, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'عدد المنتجات: ${_count(s)}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.4),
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
