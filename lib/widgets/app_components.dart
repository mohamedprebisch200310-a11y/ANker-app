import 'package:flutter/material.dart';
import '../models/anker_assets.dart';
import '../models/product_model.dart';
import '../theme/app_theme.dart';

class AppComponents {
  static void showMessage(BuildContext context, String text,
      {bool isError = false, int? seconds}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: seconds != null
            ? Duration(seconds: seconds)
            : Duration(milliseconds: isError ? 3000 : 1800),
        backgroundColor: isError ? AppTheme.danger : AppTheme.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          text,
          style: const TextStyle(color: Colors.white, fontFamily: 'PlexArabic'),
        ),
      ),
    );
  }

  static IconData categoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.all:
        return Icons.grid_view_rounded;
      case ProductCategory.chargers:
        return Icons.bolt_rounded;
      case ProductCategory.audio:
        return Icons.headphones_rounded;
      case ProductCategory.cables:
        return Icons.cable_rounded;
    }
  }
}

/// شعار نصي بسيط: رمز البرق + ANKER
class AnkerWordmark extends StatelessWidget {
  final Color color;
  final double size;

  const AnkerWordmark({super.key, this.color = AppTheme.ink, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        Icon(Icons.bolt_rounded, color: color, size: size * 1.3),
        SizedBox(width: size * 0.15),
        Text(
          'ANKER',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: color,
            fontSize: size,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: size * 0.14,
          ),
        ),
      ],
    );
  }
}

/// السعر يُكتب دائماً من اليسار لليمين: $89.00
class PriceText extends StatelessWidget {
  final double value;
  final double size;
  final Color color;
  final bool crossed;

  const PriceText(
    this.value, {
    super.key,
    this.size = 15,
    this.color = AppTheme.ink,
    this.crossed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '\$${value.toStringAsFixed(2)}',
      textDirection: TextDirection.ltr,
      style: TextStyle(
        color: color,
        fontSize: size,
        height: 1.25,
        fontWeight: crossed ? FontWeight.w400 : FontWeight.w700,
        decoration: crossed ? TextDecoration.lineThrough : null,
        decorationColor: color,
      ),
    );
  }
}

/// صورة المنتج فوق خلفية رمادية هادئة.
class ProductImage extends StatelessWidget {
  final String path;
  final double padding;

  const ProductImage(this.path, {super.key, this.padding = 14});

  @override
  Widget build(BuildContext context) {
    final isPhoto = AnkerAssets.photoImages.contains(path);
    final fillTile = isPhoto || AnkerAssets.edgeImages.contains(path);
    final image = Image.asset(
      path,
      fit: fillTile ? BoxFit.cover : BoxFit.contain,
      // الدمج يحوّل الخلفية البيضاء للصورة إلى نفس لون البطاقة
      color: isPhoto ? null : AppTheme.tile,
      colorBlendMode: isPhoto ? null : BlendMode.multiply,
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.devices_other, size: 40, color: AppTheme.muted),
      ),
    );
    return ColoredBox(
      color: AppTheme.tile,
      child: fillTile
          ? SizedBox.expand(child: image)
          : Padding(padding: EdgeInsets.all(padding), child: SizedBox.expand(child: image)),
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: obscureText ? 1 : maxLines,
      onChanged: onChanged,
      style: const TextStyle(color: AppTheme.ink, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 21),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// قائمة منسدلة بنفس شكل حقول الإدخال.
class AppDropdown<T> extends StatelessWidget {
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  const AppDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.ink),
          style: const TextStyle(color: AppTheme.ink, fontSize: 15, fontFamily: 'PlexArabic'),
          items: options.entries
              .map((e) => DropdownMenuItem<T>(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}

/// أزرار الكمية:  -  1  +
class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final double size;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.size = 40,
  });

  Widget _button(IconData icon, String tooltip, VoidCallback? onTap) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: size * 0.45),
      color: AppTheme.ink,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: size, height: size),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.tile,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(Icons.remove, 'إنقاص الكمية', onMinus),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
          _button(Icons.add, 'زيادة الكمية', onPlus),
        ],
      ),
    );
  }
}

/// رسالة عندما تكون القائمة فارغة.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? buttonText;
  final VoidCallback? onPressed;

  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppTheme.muted),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted, fontSize: 15),
            ),
            if (buttonText != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                ),
                child: Text(buttonText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// عنوان أعلى كل تبويب.
class TabHeader extends StatelessWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;

  const TabHeader({super.key, required this.title, this.leading, this.trailing});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          if (leading != null) PositionedDirectional(start: 6, child: leading!),
          if (trailing != null) PositionedDirectional(end: 10, child: trailing!),
        ],
      ),
    );
  }
}
