// lib/core/theme/app_theme.dart
// NATIV — Luxury Fashion App Theme
// Palette: Deep Black + Warm Gold + Cream White
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NativColors {
  NativColors._();

  // Core palette
  static const black      = Color(0xFF0A0A0A);
  static const blackSoft  = Color(0xFF111111);
  static const blackCard  = Color(0xFF161616);
  static const blackBorder= Color(0xFF242424);

  static const gold       = Color(0xFFC9A84C);
  static const goldLight  = Color(0xFFE2C47A);
  static const goldDark   = Color(0xFF9E7B2F);
  static const goldGlow   = Color(0x33C9A84C);

  static const cream      = Color(0xFFF5F0E8);
  static const creamMuted = Color(0xFFBDB5A6);
  static const creamDim   = Color(0xFF6B6459);

  static const white      = Color(0xFFFFFFFF);
  static const error      = Color(0xFFE05252);
  static const success    = Color(0xFF4CAF7D);
  static const whatsapp   = Color(0xFF25D366);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: NativColors.black,
    colorScheme: const ColorScheme.dark(
      primary:         NativColors.gold,
      onPrimary:       NativColors.black,
      secondary:       NativColors.goldLight,
      onSecondary:     NativColors.black,
      surface:         NativColors.blackCard,
      onSurface:       NativColors.cream,
      error:           NativColors.error,
      outline:         NativColors.blackBorder,
      surfaceVariant:  NativColors.blackSoft,
      onSurfaceVariant:NativColors.creamMuted,
    ),

    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor:  NativColors.black,
      foregroundColor:  NativColors.cream,
      elevation:        0,
      scrolledUnderElevation: 0,
      centerTitle:      true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        color:       NativColors.cream,
        fontSize:    16,
        fontWeight:  FontWeight.w500,
        letterSpacing: 3,
      ),
    ),

    // Cards
    cardTheme: CardThemeData(
      color:       NativColors.blackCard,
      elevation:   0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: NativColors.blackBorder, width: 0.5),
      ),
    ),

    // Input fields
    inputDecorationTheme: InputDecorationTheme(
      filled:    true,
      fillColor: NativColors.blackSoft,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: NativColors.blackBorder, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: NativColors.blackBorder, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: NativColors.gold, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: NativColors.error, width: 1),
      ),
      labelStyle:    const TextStyle(color: NativColors.creamMuted, fontSize: 14),
      hintStyle:     const TextStyle(color: NativColors.creamDim,   fontSize: 14),
      prefixIconColor: NativColors.creamDim,
      suffixIconColor: NativColors.creamDim,
    ),

    // Filled buttons → Gold
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: NativColors.gold,
        foregroundColor: NativColors.black,
        elevation:       0,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    // Outlined buttons
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: NativColors.gold,
        side: const BorderSide(color: NativColors.gold, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    // Text buttons
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: NativColors.gold),
    ),

    // Bottom nav
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor:     NativColors.blackCard,
      selectedItemColor:   NativColors.gold,
      unselectedItemColor: NativColors.creamDim,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color:     NativColors.blackBorder,
      thickness: 0.5,
    ),

    // Icon
    iconTheme: const IconThemeData(color: NativColors.creamMuted, size: 22),

    // Chips
    chipTheme: ChipThemeData(
      backgroundColor:    NativColors.blackSoft,
      selectedColor:      NativColors.gold,
      labelStyle: const TextStyle(color: NativColors.cream, fontSize: 12),
      side: const BorderSide(color: NativColors.blackBorder, width: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),

    // Text
    textTheme: const TextTheme(
      displayLarge:  TextStyle(color: NativColors.cream, fontWeight: FontWeight.w300, letterSpacing: -1),
      displayMedium: TextStyle(color: NativColors.cream, fontWeight: FontWeight.w300),
      headlineLarge: TextStyle(color: NativColors.cream, fontWeight: FontWeight.w500, letterSpacing: 1),
      headlineMedium:TextStyle(color: NativColors.cream, fontWeight: FontWeight.w500),
      headlineSmall: TextStyle(color: NativColors.cream, fontWeight: FontWeight.w500),
      titleLarge:    TextStyle(color: NativColors.cream, fontWeight: FontWeight.w500, letterSpacing: 0.5),
      titleMedium:   TextStyle(color: NativColors.cream, fontWeight: FontWeight.w500),
      titleSmall:    TextStyle(color: NativColors.creamMuted, fontWeight: FontWeight.w400),
      bodyLarge:     TextStyle(color: NativColors.cream, height: 1.6),
      bodyMedium:    TextStyle(color: NativColors.creamMuted, height: 1.5),
      bodySmall:     TextStyle(color: NativColors.creamDim, fontSize: 12),
      labelLarge:    TextStyle(color: NativColors.cream, fontWeight: FontWeight.w600, letterSpacing: 1),
      labelMedium:   TextStyle(color: NativColors.creamMuted, fontSize: 12),
    ),
  );
}