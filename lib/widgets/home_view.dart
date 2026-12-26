import 'package:flutter/material.dart';
import '../models/anker_assets.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'app_components.dart';

/// تبويب الرئيسية: الشعار + البحث + البانر + الأقسام + المنتجات.
class HomeView extends StatelessWidget {
  final UserModel user;
  final int maxDiscount;
  final ProductCategory selectedCategory;
  final ValueChanged<ProductCategory> onSelectCategory;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenOffers;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenProfile;
  final Future<void> Function() onRefresh;
  final Widget productsSliver;

  const HomeView({
    super.key,
    required this.user,
    required this.maxDiscount,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.searchController,
    required this.onSearch,
    required this.onOpenOffers,
    required this.onSeeAll,
    required this.onOpenProfile,
    required this.onRefresh,
    required this.productsSliver,
  });

  bool get _isSearching => searchController.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.ink,
      onRefresh: onRefresh,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: SearchField(controller: searchController, onChanged: onSearch),
            ),
          ),
          if (!_isSearching) SliverToBoxAdapter(child: _buildBanner()),
          SliverToBoxAdapter(
            child: CategoryTiles(selected: selectedCategory, onSelect: onSelectCategory),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 4, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isSearching ? 'نتائج البحث' : 'المنتجات',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  TextButton(onPressed: onSeeAll, child: const Text('عرض الأقسام')),
                ],
              ),
            ),
          ),
          productsSliver,
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final letter = user.name.isEmpty ? '؟' : user.name.characters.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AnkerWordmark(size: 21),
                Text(
                  'أهلاً، ${user.name}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'حسابي',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onOpenProfile,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.ink,
                child: Text(
                  letter,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    final hasOffers = maxDiscount > 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                AnkerAssets.aboutSetup,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.3),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [Color(0xF5111111), Color(0xD9111111), Color(0x33111111)],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasOffers ? 'عروض أنكر\nخصم حتى $maxDiscount%' : 'منتجات أنكر\nالأصلية',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'شواحن، صوتيات وكيبلات',
                    style: TextStyle(color: Color(0xFFD9D9D6), fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: hasOffers ? onOpenOffers : onSeeAll,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.ink,
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontFamily: 'PlexArabic',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('تسوّق الآن'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 17),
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

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث عن منتج...',
        prefixIcon: const Icon(Icons.search, size: 22),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'مسح البحث',
                icon: const Icon(Icons.close, size: 19),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
    );
  }
}

/// مربعات الأقسام الأربعة.
class CategoryTiles extends StatelessWidget {
  final ProductCategory selected;
  final ValueChanged<ProductCategory> onSelect;

  const CategoryTiles({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: ProductCategory.values.map((category) {
            final isSelected = category == selected;
            final color = isSelected ? Colors.white : AppTheme.ink;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Material(
                  color: isSelected ? AppTheme.ink : AppTheme.tile,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelect(category),
                    child: Semantics(
                      selected: isSelected,
                      button: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                        child: Column(
                          children: [
                            Icon(AppComponents.categoryIcon(category), color: color, size: 24),
                            const SizedBox(height: 6),
                            Text(
                              category.labelAr,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: color,
                                fontSize: 11.5,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
