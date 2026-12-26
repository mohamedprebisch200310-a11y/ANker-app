import 'package:flutter/material.dart';
import '../models/anker_assets.dart';
import '../models/product_model.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

/// صفحة المدير لإضافة منتج جديد أو تعديل منتج موجود.
class ProductFormPage extends StatefulWidget {
  final ProductModel? existingProduct;

  const ProductFormPage({super.key, this.existingProduct});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedImage;
  late ProductCategory _selectedCategory;
  bool _isSaving = false;

  bool get _isNew => widget.existingProduct == null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _qtyCtrl = TextEditingController(text: p?.quantity.toString() ?? '');
    _priceCtrl = TextEditingController(text: p?.price.toString() ?? '');
    _discountCtrl = TextEditingController(text: p?.discountPercent.toString() ?? '0');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _selectedImage = p?.imagePath ?? AnkerAssets.charger140W;
    _selectedCategory = p?.category ?? ProductCategory.chargers;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final qty = int.tryParse(_qtyCtrl.text.trim());
    final price = double.tryParse(_priceCtrl.text.trim());
    final discount = int.tryParse(_discountCtrl.text.trim()) ?? 0;

    if (name.isEmpty ||
        qty == null ||
        price == null ||
        qty < 0 ||
        price < 0 ||
        discount < 0 ||
        discount > 90) {
      AppComponents.showMessage(context, 'أدخل بيانات صحيحة ونسبة خصم بين 0 و 90', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    final existing = widget.existingProduct;
    if (existing == null) {
      await DatabaseHelper.instance.insertProduct(
        ProductModel(
          name: name,
          quantity: qty,
          price: price,
          discountPercent: discount,
          description: _descCtrl.text.trim(),
          imagePath: _selectedImage,
          category: _selectedCategory,
        ),
      );
    } else {
      existing.updateDetails(
        name: name,
        quantity: qty,
        price: price,
        discountPercent: discount,
        description: _descCtrl.text.trim(),
        imagePath: _selectedImage,
        category: _selectedCategory,
      );
      await DatabaseHelper.instance.updateProduct(existing);
    }
    if (mounted) Navigator.pop(context, true);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    final basePrice = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
    final discount = (int.tryParse(_discountCtrl.text.trim()) ?? 0).clamp(0, 90);
    final finalPrice = basePrice * (1 - discount / 100);

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'إضافة منتج للمخزن' : 'تعديل المنتج')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(height: 190, child: ProductImage(_selectedImage, padding: 18)),
            ),
            _label('صورة المنتج'),
            AppDropdown<String>(
              value: _selectedImage,
              options: AnkerAssets.imageLabels,
              onChanged: (val) => setState(() => _selectedImage = val),
            ),
            _label('القسم'),
            AppDropdown<ProductCategory>(
              value: _selectedCategory,
              options: {
                for (final c in ProductCategory.values)
                  if (c != ProductCategory.all) c: c.labelAr,
              },
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            _label('اسم المنتج'),
            AppTextField(
              controller: _nameCtrl,
              hint: 'اسم المنتج',
              icon: Icons.inventory_2_outlined,
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('السعر الأصلي (\$)'),
                      AppTextField(
                        controller: _priceCtrl,
                        hint: '0.00',
                        icon: Icons.attach_money,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('الخصم % (0-90)'),
                      AppTextField(
                        controller: _discountCtrl,
                        hint: '0',
                        icon: Icons.local_offer_outlined,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.card(r: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('السعر بعد التخفيض'),
                  PriceText(finalPrice, size: 17),
                ],
              ),
            ),
            _label('الكمية المتوفرة في المخزن'),
            AppTextField(
              controller: _qtyCtrl,
              hint: '0',
              icon: Icons.numbers,
              keyboardType: TextInputType.number,
            ),
            _label('وصف المنتج'),
            AppTextField(
              controller: _descCtrl,
              hint: 'وصف المنتج',
              icon: Icons.description_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isNew ? 'حفظ المنتج' : 'حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}
