import 'package:flutter/material.dart';

/// ألوان وشكل التطبيق. غيّر هنا فقط ليتغير التصميم في كل الشاشات.
class AppTheme {
  static const Color background = Color(0xFFFAFAF9); // خلفية الشاشات
  static const Color surface = Color(0xFFFFFFFF); // البطاقات
  static const Color tile = Color(0xFFF0F0EE); // خلفية صور المنتجات
  static const Color border = Color(0xFFE7E7E4);
  static const Color ink = Color(0xFF111111); // الأسود الأساسي (نصوص وأزرار)
  static const Color muted = Color(0xFF6B6B68); // نصوص ثانوية
  static const Color danger = Color(0xFFC0392B); // خصم / حذف / خطأ
  static const Color success = Color(0xFF2E7D4F);
  static const Color star = Color(0xFFF2A51F);

  static const double radius = 16;

  static BoxDecoration card({double r = radius}) => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(r),
        border: Border.all(color: border),
      );

  static ThemeData get theme {
    OutlineInputBorder line(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlexArabic',
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: ink,
        onPrimary: Colors.white,
        secondary: ink,
        surface: surface,
        onSurface: ink,
        error: danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'PlexArabic',
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tile,
        hintStyle: const TextStyle(color: muted, fontSize: 14),
        prefixIconColor: muted,
        suffixIconColor: muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: line(Colors.transparent),
        enabledBorder: line(Colors.transparent),
        focusedBorder: line(ink, 1.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFCFCFCC),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(0, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: 'PlexArabic',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: ink),
          minimumSize: const Size(0, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontFamily: 'PlexArabic',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: const TextStyle(
            fontFamily: 'PlexArabic',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      dividerTheme: const DividerThemeData(color: border, space: 1),
    );
  }
}
