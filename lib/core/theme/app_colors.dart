// ============================================================
// lib/core/theme/app_colors.dart
// نظام الألوان الاحترافي لمتجر الملابس
// ============================================================
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  /// الألوان الأساسية (Primary Palette)
  /// نطاق فاخر للملابس النسائية والرجالية
  static const Color primaryDark = Color(0xFF5A2E7F);      // أرجواني عميق
  static const Color primary = Color(0xFF7C3FED);          // أرجواني أساسي (Vibrant)
  static const Color primaryLight = Color(0xFFA78BFA);     // أرجواني فاتح
  static const Color primaryLightest = Color(0xFFF3E8FF);  // أرجواني أفتح جداً

  /// الألوان الثانوية (Secondary Palette)
  /// ألوان متممة عصرية
  static const Color secondaryDark = Color(0xFF0F766E);    // تيركواز عميق
  static const Color secondary = Color(0xFF14B8A6);        // تيركواز أساسي
  static const Color secondaryLight = Color(0xFF99F6E4);   // تيركواز فاتح
  static const Color secondaryLightest = Color(0xFFF0FDFA);// تيركواز أفتح

  /// الألوان الثالثة (Tertiary Palette)
  /// للتنويع والتركيز
  static const Color tertiaryDark = Color(0xFFCD4F39);     // مرجاني عميق
  static const Color tertiary = Color(0xFFEF4444);         // مرجاني/أحمر
  static const Color tertiaryLight = Color(0xFFFCA5A5);    // مرجاني فاتح
  static const Color tertiaryLightest = Color(0xFFFEE2E2); // مرجاني أفتح

  /// الألوان المحايدة (Neutral Palette)
  static const Color darkest = Color(0xFF0F172A);     // أسود تقريباً
  static const Color dark = Color(0xFF1E293B);        // رمادي غامق جداً
  static const Color darkGrey = Color(0xFF475569);    // رمادي غامق
  static const Color grey = Color(0xFF94A3B8);        // رمادي متوسط
  static const Color lightGrey = Color(0xFFCBD5E1);   // رمادي فاتح
  static const Color lightGreyBg = Color(0xFFF1F5F9);// رمادي فاتح جداً (خلفية)
  static const Color lightest = Color(0xFFFAFAFA);    // أبيض شبه نقي
  static const Color white = Color(0xFFFFFFFF);       // أبيض نقي

  /// حالات خاصة (Status Colors)
  static const Color success = Color(0xFF10B981);     // أخضر النجاح
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);     // أصفر التحذير
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);       // أحمر الخطأ
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0EA5E9);        // أزرق المعلومات
  static const Color infoLight = Color(0xFFE0F2FE);

  /// ألوان ديناميكية (للتصنيفات)
  static const List<Color> categoryColors = [
    Color(0xFF7C3FED),  // أرجواني - الأساسي
    Color(0xFFEC4899),  // وردي
    Color(0xFF14B8A6),  // تيركواز
    Color(0xFFF97316),  // برتقالي
    Color(0xFF3B82F6),  // أزرق
    Color(0xFF8B5CF6),  // بنفسجي
  ];

  /// ألوان Gradient احترافية
  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tertiary, Color(0xFFFB7185)],
  );

  static const LinearGradient coolGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [secondary, Color(0xFF06B6D4)],
  );

  /// الظلال (Shadows)
  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> mediumShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> hardShadow = [
    BoxShadow(
      color: Color(0x2A000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Elevated Shadow (للـ Cards في الـ Lists)
  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x15000000),
      blurRadius: 12,
      offset: Offset(0, 3),
    ),
  ];
}

