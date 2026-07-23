// ============================================================
// lib/core/theme/app_typography.dart
// نظام الخطوط والـ Text Styles الاحترافي
// ============================================================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  /// الخط الأساسي (Cairo للعربية)
  static TextTheme get cairoTextTheme => GoogleFonts.cairoTextTheme();

  /// Headline Styles (العناوين الكبيرة)
  static TextStyle get headline1 => GoogleFonts.cairo(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.darkest,
    height: 1.2,
  );

  static TextStyle get headline2 => GoogleFonts.cairo(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.dark,
    height: 1.25,
  );

  static TextStyle get headline3 => GoogleFonts.cairo(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.dark,
    height: 1.3,
  );

  /// Title Styles (العناوين المتوسطة)
  static TextStyle get title1 => GoogleFonts.cairo(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.dark,
    height: 1.4,
  );

  static TextStyle get title2 => GoogleFonts.cairo(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.darkGrey,
    height: 1.4,
  );

  static TextStyle get title3 => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.darkGrey,
    height: 1.5,
  );

  /// Body Styles (نصوص الجسم)
  static TextStyle get bodyLarge => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.15,
    color: AppColors.dark,
    height: 1.5,
  );

  static TextStyle get body => GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.25,
    color: AppColors.darkGrey,
    height: 1.57,
  );

  static TextStyle get bodySmall => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    color: AppColors.grey,
    height: 1.66,
  );

  /// Label Styles (التسميات والـ Buttons)
  static TextStyle get labelLarge => GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.dark,
    height: 1.43,
  );

  static TextStyle get labelMedium => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AppColors.darkGrey,
    height: 1.67,
  );

  static TextStyle get labelSmall => GoogleFonts.cairo(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: AppColors.grey,
    height: 1.45,
  );

  /// Display Styles (للـ Hero Sections)
  static TextStyle get display => GoogleFonts.cairo(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    color: AppColors.darkest,
    height: 1.1,
  );

  /// Caption Style
  static TextStyle get caption => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.3,
    color: AppColors.grey,
    height: 1.67,
  );

  /// Overline Style (للـ Badges و Labels الصغيرة)
  static TextStyle get overline => GoogleFonts.cairo(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AppColors.darkGrey,
    height: 1.6,
    textBaseline: TextBaseline.alphabetic,
  );

  /// Special Styles
  /// للأسعار والأرقام المهمة
  static TextStyle get priceStyle => GoogleFonts.cairo(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.primary,
    height: 1.2,
  );

  /// للـ Product Cards
  static TextStyle get productName => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.dark,
    height: 1.4,
  );

  static TextStyle get productCategory => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    color: AppColors.grey,
    height: 1.5,
  );

  /// للـ Buttons
  static TextStyle get buttonText => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.white,
    height: 1.5,
  );

  static TextStyle get buttonTextSmall => GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.white,
    height: 1.43,
  );

  /// للـ Errors والـ Validation
  static TextStyle get errorText => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    color: AppColors.error,
    height: 1.5,
  );

  static TextStyle get successText => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    color: AppColors.success,
    height: 1.5,
  );
}

