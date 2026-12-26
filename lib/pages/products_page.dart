import 'package:flutter/material.dart';
import '../models/cart_order_models.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_view.dart';
import '../widgets/app_components.dart';
import '../widgets/cart_view.dart';
import '../widgets/home_view.dart';
import '../widgets/orders_and_profile.dart';
import '../widgets/product_card.dart';
import '../widgets/shop_view.dart';
import 'checkout_page.dart';
import 'login_page.dart';
import 'product_details_page.dart';
import 'product_form_page.dart';

/// الصفحة الأساسية بعد تسجيل الدخول، وفيها الشريط السفلي.
/// الزبون: الرئيسية، المتجر، المفضلة، السلة، حسابي.
/// المدير: المخزون، الطلبات، حسابي.
class ProductsPage extends StatefulWidget {
  final UserModel currentUser;

  const ProductsPage({super.key, required this.currentUser});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  // أرقام تبويبات الزبون (2 = المفضلة، 3 = السلة)
  static const int _homeTab = 0;
  static const int _shopTab = 1;
  static const int _customerProfileTab = 4;

  final _searchCtrl = TextEditingController();
  final List<CartItemModel> _cart = [];

  int _tab = 0;
  bool _isLoading = true;
  List<ProductModel> _products = [];
  List<OrderRecordModel> _orders = [];
  Set<int> _favoriteIds = <int>{};
  Map<int, ProductRating> _ratings = <int, ProductRating>{};
  StoreStats? _stats;

  ProductCategory _selectedCategory = ProductCategory.all;
  bool _lowStockOnly = false;
  ShopSection? _shopSection;

  bool get _isAdmin => widget.currentUser.isAdmin;

  int get _cartTotalItems => _cart.fold<int>(0, (sum, item) => sum + item.selectedQuantity);

  double get _cartTotalPrice => _cart.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------------- تحميل البيانات ----------------
  Future<void> _loadData() async {
    final db = DatabaseHelper.instance;
    final email = widget.currentUser.email;
    final products = await db.getProducts();
    final ratings = await db.getRatingsSummary();
    final orders = await db.getOrders(customerEmail: _isAdmin ? null : email);
    final favorites = _isAdmin ? <int>{} : await db.getFavoriteIds(email);
    final stats = _isAdmin ? await db.getStoreStats() : null;
    if (!mounted) return;
    setState(() {
      _products = products;
      _ratings = ratings;
      _orders = orders;
      _favoriteIds = favorites;
      _stats = stats;
      _isLoading = false;
    });
  }

  // المنتجات بعد تطبيق القسم والبحث وفلتر المخزون المنخفض
  List<ProductModel> get _visibleProducts {
    final query = _searchCtrl.text.trim().toLowerCase();
    return _products.where((p) {
      if (_selectedCategory != ProductCategory.all && p.category != _selectedCategory) return false;
      if (_lowStockOnly && p.quantity > 5) return false;
      return query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
    }).toList();
  }

  // ---------------- المفضلة ----------------
  Future<bool> _toggleFavorite(ProductModel product) async {
    final id = product.id;
    if (id == null) return false;
    final nowFavorite = await DatabaseHelper.instance.toggleFavorite(widget.currentUser.email, id);
    if (!mounted) return nowFavorite;
    setState(() {
      if (nowFavorite) {
        _favoriteIds.add(id);
      } else {
        _favoriteIds.remove(id);
      }
    });
    AppComponents.showMessage(
      context,
      nowFavorite ? 'أُضيف "${product.name}" إلى المفضلة' : 'أُزيل "${product.name}" من المفضلة',
    );
    return nowFavorite;
  }

  // ---------------- السلة ----------------
  void _addToCart(ProductModel product, {int count = 1}) {
    if (!product.isAvailable) {
      AppComponents.showMessage(context, 'المنتج غير متوفر في المخزن حالياً', isError: true);
      return;
    }

    final index = _cart.indexWhere((c) => c.product.id == product.id);
    final inCart = index >= 0 ? _cart[index].selectedQuantity : 0;
    if (inCart + count > product.quantity) {
      AppComponents.showMessage(
        context,
        'المتوفر في المخزن ${product.quantity} فقط، وفي سلتك $inCart',
        isError: true,
      );
      return;
    }

    setState(() {
      if (index >= 0) {
        _cart[index].selectedQuantity += count;
      } else {
        _cart.add(CartItemModel(product: product, selectedQuantity: count));
      }
    });
    AppComponents.showMessage(context, 'تمت إضافة "${product.name}" إلى السلة');
  }

  void _increaseItem(CartItemModel item) {
    if (item.selectedQuantity >= item.product.quantity) {
      AppComponents.showMessage(context, 'لا توجد كمية إضافية في المخزن', isError: true);
      return;
    }
    setState(() => item.selectedQuantity += 1);
  }

  void _decreaseItem(CartItemModel item) {
    setState(() {
      if (item.selectedQuantity > 1) {
        item.selectedQuantity -= 1;
      } else {
        _cart.remove(item);
      }
    });
  }

  Future<void> _openCheckout() async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => CheckoutPage(
          user: widget.currentUser,
          cart: List<CartItemModel>.from(_cart),
        ),
      ),
    );
    if (message == null || !mounted) return; // رجع بدون تأكيد
    setState(() {
      _cart.clear();
      _tab = _customerProfileTab; // نعرض الطلب الجديد في "طلباتي السابقة"
    });
    await _loadData();
    if (!mounted) return;
    AppComponents.showMessage(context, message);
  }

  // ---------------- فتح الصفحات ----------------
  void _openProductDetails(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsPage(
          product: product,
          user: widget.currentUser,
          isFavorite: _favoriteIds.contains(product.id),
          onReviewsChanged: _loadData,
          onToggleFavorite: () => _toggleFavorite(product),
          onAddToCart: (count) => _addToCart(product, count: count),
        ),
      ),
    );
  }

  Future<void> _openProductForm({ProductModel? existingProduct}) async {
    if (!_isAdmin) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => ProductFormPage(existingProduct: existingProduct)),
    );
    if (saved != true || !mounted) return;
    await _loadData();
    if (!mounted) return;
    AppComponents.showMessage(context, 'تم تحديث بيانات المنتج في المخزن');
  }

  Future<void> _deleteProduct(ProductModel product) async {
    if (!_isAdmin || product.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المنتج؟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        content: Text('سيُحذف "${product.name}" من المخزن نهائياً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await DatabaseHelper.instance.deleteProduct(product.id!);
    await _loadData();
    if (!mounted) return;
    AppComponents.showMessage(context, 'تم حذف "${product.name}"');
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  void _openShop(ShopSection? section) {
    setState(() {
      _shopSection = section;
      _tab = _shopTab;
    });
  }

  // ---------------- بناء الشاشة ----------------
  Widget _productsSliver(List<ProductModel> products) {
    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          text: 'لا توجد منتجات مطابقة في المخزن حالياً',
        ),
      );
    }
    return ProductGrid(
      products: products,
      ratings: _ratings,
      favoriteIds: _favoriteIds,
      onOpen: _openProductDetails,
      onToggleFavorite: _toggleFavorite,
      onAddToCart: _addToCart,
    );
  }

  List<Widget> _adminTabs() => [
        AdminInventoryView(
          stats: _stats,
          allProducts: _products,
          visibleProducts: _visibleProducts,
          ratings: _ratings,
          lowStockOnly: _lowStockOnly,
          onToggleLowStock: () => setState(() => _lowStockOnly = !_lowStockOnly),
          selectedCategory: _selectedCategory,
          onSelectCategory: (c) => setState(() => _selectedCategory = c),
          searchController: _searchCtrl,
          onSearch: (_) => setState(() {}),
          onRefresh: _loadData,
          onOpen: _openProductDetails,
          onEdit: (p) => _openProductForm(existingProduct: p),
          onDelete: _deleteProduct,
        ),
        OrdersView(orders: _orders, onRefresh: _loadData),
        ProfileView(user: widget.currentUser, orders: _orders, onLogout: _logout),
      ];

  List<Widget> _customerTabs() {
    final favorites = _products.where((p) => _favoriteIds.contains(p.id)).toList();
    return [
      HomeView(
        user: widget.currentUser,
        maxDiscount: _products.fold<int>(
          0,
          (max, p) => p.discountPercent > max ? p.discountPercent : max,
        ),
        selectedCategory: _selectedCategory,
        onSelectCategory: (c) => setState(() => _selectedCategory = c),
        searchController: _searchCtrl,
        onSearch: (_) => setState(() {}),
        onOpenOffers: () => _openShop(ShopSection.offers),
        onSeeAll: () => _openShop(null),
        onOpenProfile: () => setState(() => _tab = _customerProfileTab),
        onRefresh: _loadData,
        productsSliver: _productsSliver(_visibleProducts),
      ),
      ShopView(
        products: _products,
        section: _shopSection,
        onSelect: (s) => setState(() => _shopSection = s),
        gridBuilder: _productsSliver,
      ),
      Column(
        children: [
          TabHeader(title: 'المفضلة (${favorites.length})'),
          Expanded(
            child: favorites.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border,
                    text: 'لم تضف أي منتج للمفضلة بعد',
                    buttonText: 'تصفّح المنتجات',
                    onPressed: () => setState(() => _tab = _homeTab),
                  )
                : CustomScrollView(slivers: [_productsSliver(favorites)]),
          ),
        ],
      ),
      CartView(
        cart: _cart,
        total: _cartTotalPrice,
        onIncrease: _increaseItem,
        onDecrease: _decreaseItem,
        onRemove: (item) => setState(() => _cart.remove(item)),
        onClear: () => setState(_cart.clear),
        onBrowse: () => setState(() => _tab = _homeTab),
        onCheckout: _openCheckout,
      ),
      ProfileView(user: widget.currentUser, orders: _orders, onLogout: _logout),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final insideSection = !_isAdmin && _tab == _shopTab && _shopSection != null;

    return PopScope(
      // زر الرجوع: يخرج من القسم، ثم يرجع للرئيسية، ثم يخرج من التطبيق
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() {
          if (insideSection) {
            _shopSection = null;
          } else {
            _tab = 0;
          }
        });
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.ink))
              : IndexedStack(
                  index: _tab,
                  children: _isAdmin ? _adminTabs() : _customerTabs(),
                ),
        ),
        floatingActionButton: _isAdmin && _tab == 0
            ? FloatingActionButton.extended(
                backgroundColor: AppTheme.ink,
                foregroundColor: Colors.white,
                onPressed: _openProductForm,
                icon: const Icon(Icons.add),
                label: const Text('إضافة منتج'),
              )
            : null,
        bottomNavigationBar: _BottomBar(
          current: _tab,
          onTap: (i) {
            FocusScope.of(context).unfocus();
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            setState(() {
              // الضغط على المتجر وهو مفتوح يرجع لقائمة الأقسام
              if (!_isAdmin && i == _shopTab && _tab == _shopTab) _shopSection = null;
              _tab = i;
            });
          },
          items: _isAdmin
              ? const [
                  _BarItem(Icons.inventory_2_outlined, Icons.inventory_2, 'المخزون'),
                  _BarItem(Icons.receipt_long_outlined, Icons.receipt_long, 'الطلبات'),
                  _BarItem(Icons.person_outline, Icons.person, 'حسابي'),
                ]
              : [
                  const _BarItem(Icons.home_outlined, Icons.home, 'الرئيسية'),
                  const _BarItem(Icons.storefront_outlined, Icons.storefront, 'المتجر'),
                  const _BarItem(Icons.favorite_border, Icons.favorite, 'المفضلة'),
                  _BarItem(
                    Icons.shopping_bag_outlined,
                    Icons.shopping_bag,
                    'السلة',
                    badge: _cartTotalItems,
                  ),
                  const _BarItem(Icons.person_outline, Icons.person, 'حسابي'),
                ],
        ),
      ),
    );
  }
}

class _BarItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;

  const _BarItem(this.icon, this.activeIcon, this.label, {this.badge = 0});
}

/// الشريط السفلي.
class _BottomBar extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  final List<_BarItem> items;

  const _BottomBar({required this.current, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: const Border(top: BorderSide(color: AppTheme.border)),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final active = i == current;
            final color = active ? AppTheme.ink : AppTheme.muted;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Semantics(
                  selected: active,
                  button: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Badge(
                          isLabelVisible: item.badge > 0,
                          backgroundColor: AppTheme.ink,
                          textColor: Colors.white,
                          label: Text('${item.badge}'),
                          child: Icon(active ? item.activeIcon : item.icon, color: color, size: 24),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: TextStyle(
                            color: color,
                            fontSize: 11.5,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
