// ============================================================
// lib/core/theme/theme_extensions.dart
// Extensions مفيدة لتحسين الـ UI/UX
// ============================================================
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

extension ContextExtensions on BuildContext {
  /// Get theme data
  ThemeData get theme => Theme.of(this);
  
  /// Get color scheme
  ColorScheme get colorScheme => theme.colorScheme;

  /// Get screen size
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  /// Get device padding (notch, status bar, etc.)
  EdgeInsets get devicePadding => MediaQuery.of(this).padding;
  EdgeInsets get deviceViewInsets => MediaQuery.of(this).viewInsets;

  /// Check device orientation
  bool get isPortrait => screenSize.width < screenSize.height;
  bool get isLandscape => !isPortrait;

  /// Check if device is small (mobile)
  bool get isSmallDevice => screenWidth < 480;
  bool get isMediumDevice => screenWidth < 720;
  bool get isLargeDevice => screenWidth >= 720;

  /// Get responsive values
  double responsiveValue({
    required double smallDevice,
    required double mediumDevice,
    required double largeDevice,
  }) {
    if (isSmallDevice) return smallDevice;
    if (isMediumDevice) return mediumDevice;
    return largeDevice;
  }

  /// Show snackbar
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 4),
    SnackBarBehavior? behavior,
    Color? backgroundColor,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        behavior: behavior ?? SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
      ),
    );
  }

  /// Show error snackbar
  void showErrorSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 4),
  }) {
    showSnackBar(
      message,
      duration: duration,
      backgroundColor: AppColors.error,
    );
  }

  /// Show success snackbar
  void showSuccessSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    showSnackBar(
      message,
      duration: duration,
      backgroundColor: AppColors.success,
    );
  }
}

extension TextExtensions on Text {
  /// Create text with custom style
  Text withStyle(TextStyle style) {
    return Text(
      data ?? '',
      style: style,
      textAlign: textAlign,
      textDirection: textDirection,
      softWrap: softWrap,
      overflow: overflow,
      textScaleFactor: textScaleFactor,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
    );
  }
}

extension ColorExtensions on Color {
  /// Lighten color
  Color lighten([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final lightened = hsl.withLightness(
      (hsl.lightness + amount).clamp(0.0, 1.0),
    );
    return lightened.toColor();
  }

  /// Darken color
  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final darkened = hsl.withLightness(
      (hsl.lightness - amount).clamp(0.0, 1.0),
    );
    return darkened.toColor();
  }

  /// Get contrasting text color (black or white)
  Color getContrastingTextColor() {
    final luminance = computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

extension DoubleExtensions on double {
  /// Format as currency
  String toCurrency({String symbol = 'ج.م'}) {
    return '${toStringAsFixed(0)} $symbol';
  }

  /// Format with 1 decimal
  String toOneDecimal() => toStringAsFixed(1);

  /// Format with 2 decimals
  String toTwoDecimals() => toStringAsFixed(2);

  /// Format with commas
  String toFormattedString() {
    return toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }
}

extension IntExtensions on int {
  /// Format as currency
  String toCurrency({String symbol = 'ج.م'}) {
    return '$this $symbol';
  }

  /// Add leading zero
  String toTwoDigits() => toString().padLeft(2, '0');
}

extension EdgeInsetsExtensions on EdgeInsets {
  /// Get horizontal value
  double get horizontal => left + right;

  /// Get vertical value
  double get vertical => top + bottom;

  /// Create symmetric EdgeInsets from single value
  static EdgeInsets all(double value) => EdgeInsets.all(value);

  /// Create symmetric horizontal EdgeInsets
  static EdgeInsets horizontalSymmetric(double value) =>
      EdgeInsets.symmetric(horizontal: value);

  /// Create symmetric vertical EdgeInsets
  static EdgeInsets verticalSymmetric(double value) =>
      EdgeInsets.symmetric(vertical: value);
}

extension PaddingExtensions on Widget {
  /// Add padding all sides
  Widget padding(EdgeInsets padding) {
    return Padding(padding: padding, child: this);
  }

  /// Add padding with value
  Widget paddingAll(double value) {
    return Padding(padding: EdgeInsets.all(value), child: this);
  }

  /// Add padding symmetric
  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      child: this,
    );
  }

  /// Add padding only
  Widget paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      ),
      child: this,
    );
  }

  /// Add horizontal padding
  Widget paddingHorizontal(double value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: value),
      child: this,
    );
  }

  /// Add vertical padding
  Widget paddingVertical(double value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: value),
      child: this,
    );
  }
}

extension BoxDecorationExtensions on BoxDecoration {
  /// Create gradient box decoration
  static BoxDecoration gradient({
    required Gradient gradient,
    BorderRadius? borderRadius,
    BoxShadow? boxShadow,
  }) {
    return BoxDecoration(
      gradient: gradient,
      borderRadius: borderRadius ?? BorderRadius.circular(0),
      boxShadow: boxShadow != null ? [boxShadow] : null,
    );
  }

  /// Create circular box decoration
  static BoxDecoration circle({
    Color? color,
    BoxShadow? boxShadow,
  }) {
    return BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: boxShadow != null ? [boxShadow] : null,
    );
  }

  /// Create rounded box decoration
  static BoxDecoration rounded({
    Color? color,
    double radius = 8,
    BoxShadow? boxShadow,
    Border? border,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: boxShadow != null ? [boxShadow] : null,
      border: border,
    );
  }
}

extension ListExtensions on List {
  /// Add spacing between items
  List<Widget> spaced(Widget spacer) {
    if (isEmpty) return [];
    return [
      for (int i = 0; i < length; i++) ...[
        this[i] as Widget,
        if (i < length - 1) spacer,
      ],
    ];
  }

  /// Add spacing between items with height
  List<Widget> spacedVertical(double height) {
    return spaced(SizedBox(height: height));
  }

  /// Add spacing between items horizontally
  List<Widget> spacedHorizontal(double width) {
    return spaced(SizedBox(width: width));
  }
}

extension WidgetExtensions on Widget {
  /// Wrap with container
  Widget withContainer({
    Color? color,
    EdgeInsets? padding,
    EdgeInsets? margin,
    double? width,
    double? height,
    BoxDecoration? decoration,
    AlignmentGeometry? alignment,
  }) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: decoration ??
          (color != null
              ? BoxDecoration(color: color)
              : null),
      alignment: alignment,
      child: this,
    );
  }

  /// Wrap with Center
  Widget center() => Center(child: this);

  /// Wrap with Expanded
  Widget expanded({int flex = 1}) => Expanded(flex: flex, child: this);

  /// Wrap with SizedBox
  Widget sized({double? width, double? height}) => SizedBox(
    width: width,
    height: height,
    child: this,
  );

  /// Wrap with Opacity
  Widget opacity(double value) => Opacity(opacity: value, child: this);

  /// Wrap with Visibility
  Widget visible(bool visible) => Visibility(
    visible: visible,
    child: this,
  );

  /// Add gesture detector
  Widget gestures({
    VoidCallback? onTap,
    VoidCallback? onDoubleTap,
    VoidCallback? onLongPress,
  }) =>
      GestureDetector(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: this,
      );

  /// Add material touch ripple
  Widget withRipple({
    VoidCallback? onTap,
    Color? splashColor,
    Color? highlightColor,
  }) =>
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: splashColor,
          highlightColor: highlightColor,
          child: this,
        ),
      );

  /// Add box shadow
  Widget withShadow({
    List<BoxShadow>? shadows,
    Offset offset = const Offset(0, 4),
    double blurRadius = 8,
    Color? color,
  }) {
    final finalColor = color ?? Colors.black.withValues(alpha: 0.1);
    final finalShadows = shadows ??
        [
          BoxShadow(
            color: finalColor,
            offset: offset,
            blurRadius: blurRadius,
          ),
        ];

    return Container(
      decoration: BoxDecoration(boxShadow: finalShadows),
      child: this,
    );
  }

  /// Add scale animation on tap
  Widget scaleOnTap({
    required VoidCallback onTap,
    Duration duration = const Duration(milliseconds: 150),
  }) {
    return TapScaleWidget(child: this, onTap: onTap, duration: duration);
  }
}

/// Custom widget for scale animation on tap
class TapScaleWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Duration duration;

  const TapScaleWidget({
    Key? key,
    required this.child,
    required this.onTap,
    this.duration = const Duration(milliseconds: 150),
  }) : super(key: key);

  @override
  State<TapScaleWidget> createState() => _TapScaleWidgetState();
}

class _TapScaleWidgetState extends State<TapScaleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.95).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
        ),
        child: widget.child,
      ),
    );
  }
}

