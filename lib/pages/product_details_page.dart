import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';
import '../widgets/product_card.dart';

/// صفحة تفاصيل المنتج: الصورة والسعر والوصف + آراء الزبائن + إضافة تقييم (للزبون فقط).
class ProductDetailsPage extends StatefulWidget {
  final ProductModel product;
  final UserModel user;
  final bool isFavorite;
  final VoidCallback onReviewsChanged;
  final Future<bool> Function() onToggleFavorite;
  final ValueChanged<int> onAddToCart;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.user,
    required this.isFavorite,
    required this.onReviewsChanged,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  List<ReviewModel> _reviews = [];
  bool _loading = true;
  bool _saving = false;
  bool _justSaved = false;
  int _myRating = 0;
  int _quantity = 1;
  late bool _isFavorite = widget.isFavorite;
  final TextEditingController _commentCtrl = TextEditingController();

  int get _productId => widget.product.id ?? 0;

  double get _average {
    if (_reviews.isEmpty) return 0.0;
    final total = _reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _reviews.length;
  }

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    final list = await DatabaseHelper.instance.getReviews(_productId);
    if (!mounted) return;

    // لو الزبون قيّم هذا المنتج من قبل نعبّي النموذج بتقييمه السابق
    ReviewModel? mine;
    for (final r in list) {
      if (r.userEmail == widget.user.email) {
        mine = r;
        break;
      }
    }

    setState(() {
      _reviews = list;
      _loading = false;
      if (mine != null && _myRating == 0) {
        _myRating = mine.rating;
        _commentCtrl.text = mine.comment;
      }
    });
  }

  Future<void> _submitReview() async {
    if (_myRating == 0) return;
    setState(() => _saving = true);

    await DatabaseHelper.instance.saveReview(
      ReviewModel(
        productId: _productId,
        userName: widget.user.name,
        userEmail: widget.user.email,
        rating: _myRating,
        comment: _commentCtrl.text,
      ),
    );

    widget.onReviewsChanged();
    await _loadReviews();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _justSaved = true;
    });
  }

  Future<void> _toggleFavorite() async {
    final result = await widget.onToggleFavorite();
    if (mounted) setState(() => _isFavorite = result);
  }

  Widget _stars(int filled, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: AppTheme.star,
          size: size,
        );
      }),
    );
  }

  Widget _roundButton(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.ink,
        fixedSize: const Size(44, 44),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isCustomer = !widget.user.isAdmin;

    return Scaffold(
      bottomNavigationBar: isCustomer ? _buildBuyBar(product) : null,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 340 + MediaQuery.paddingOf(context).top,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ProductImage(product.imagePath, padding: 52),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _roundButton(Icons.arrow_back, 'رجوع', () => Navigator.pop(context)),
                        if (isCustomer)
                          _roundButton(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            _isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                            _toggleFavorite,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  product.category.labelAr,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                ),
                Text(
                  product.name,
                  style: const TextStyle(fontSize: 22, height: 1.4, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriceText(product.finalPrice, size: 24),
                          if (product.hasDiscount) ...[
                            PriceText(product.price, color: AppTheme.muted, crossed: true),
                            DiscountBadge(product.discountPercent),
                          ],
                        ],
                      ),
                    ),
                    if (_reviews.isNotEmpty) ...[
                      const Icon(Icons.star_rounded, color: AppTheme.star, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${_average.toStringAsFixed(1)} (${_reviews.length})',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ),
                if (product.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    product.description,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 14.5, height: 1.7),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  product.isAvailable ? 'المخزن: ${product.quantity}' : 'نفدت الكمية من المخزن',
                  style: TextStyle(
                    color: product.quantity <= 5 ? AppTheme.danger : AppTheme.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Divider(height: 36),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'آراء الزبائن',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_reviews.isNotEmpty) _stars(_average.round()),
                  ],
                ),
                const SizedBox(height: 10),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator(color: AppTheme.ink)),
                  )
                else if (_reviews.isEmpty)
                  Text(
                    isCustomer
                        ? 'لا توجد تقييمات لهذا المنتج بعد، كن أول من يقيّمه.'
                        : 'لا توجد تقييمات لهذا المنتج بعد.',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13.5),
                  )
                else
                  ..._reviews.map(_buildReview),
                if (isCustomer) ..._buildReviewForm(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview(ReviewModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(r.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              _stars(r.rating, size: 16),
            ],
          ),
          if (r.comment.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(r.comment, style: const TextStyle(fontSize: 13.5)),
          ],
          const SizedBox(height: 4),
          Text(r.createdAt, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
        ],
      ),
    );
  }

  List<Widget> _buildReviewForm() {
    return [
      const Divider(height: 36),
      const Text('قيّم هذا المنتج', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Row(
        children: List.generate(5, (i) {
          final starNumber = i + 1;
          return IconButton(
            tooltip: '$starNumber من 5',
            padding: EdgeInsets.zero,
            onPressed: () => setState(() {
              _myRating = starNumber;
              _justSaved = false;
            }),
            icon: Icon(
              starNumber <= _myRating ? Icons.star_rounded : Icons.star_border_rounded,
              color: AppTheme.star,
              size: 34,
            ),
          );
        }),
      ),
      const SizedBox(height: 6),
      TextField(
        controller: _commentCtrl,
        maxLines: 2,
        onChanged: (_) {
          if (_justSaved) setState(() => _justSaved = false);
        },
        decoration: const InputDecoration(hintText: 'اكتب رأيك في المنتج (اختياري)'),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: (_myRating == 0 || _saving) ? null : _submitReview,
        child: Text(_saving ? 'جارٍ الحفظ...' : 'إرسال التقييم'),
      ),
      if (_justSaved)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'تم حفظ تقييمك، شكراً لك',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.success, fontSize: 13.5),
          ),
        ),
    ];
  }

  Widget _buildBuyBar(ProductModel product) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              QuantityStepper(
                value: _quantity,
                size: 46,
                onMinus: _quantity > 1 ? () => setState(() => _quantity -= 1) : null,
                onPlus: _quantity < product.quantity ? () => setState(() => _quantity += 1) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.isAvailable ? () => widget.onAddToCart(_quantity) : null,
                  icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                  label: Text(product.isAvailable ? 'أضف للسلة' : 'نفدت الكمية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
