// ============================================================
// lib/core/theme/custom_widgets.dart
// مكونات UI احترافية مخصصة
// ============================================================
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Custom Elevated Button مع تأثيرات احترافية
class PremiumButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;
  final Color? backgroundColor;
  final bool isOutlined;
  final bool isSmall;

  const PremiumButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52,
    this.backgroundColor,
    this.isOutlined = false,
    this.isSmall = false,
  }) : super(key: key);

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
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
    final bgColor = widget.backgroundColor ?? AppColors.primary;
    final isSmall = widget.isSmall;
    final padding = isSmall
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 24, vertical: 12);

    Widget child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          SizedBox(
            width: isSmall ? 16 : 20,
            height: isSmall ? 16 : 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.isOutlined ? bgColor : Colors.white,
              ),
            ),
          )
        else if (widget.icon != null) ...[
          Icon(widget.icon, size: isSmall ? 18 : 20),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: isSmall
              ? AppTypography.buttonTextSmall
              : AppTypography.buttonText,
        ),
      ],
    );

    if (widget.isOutlined) {
      return SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height,
        child: OutlinedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: bgColor, width: 1.5),
            padding: padding,
          ),
          child: child,
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ElevatedButton(
        onPressed: widget.isLoading ? null : widget.onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          padding: padding,
        ),
        child: child,
      ),
    );
  }
}

/// Custom Product Card مع تأثيرات جميلة
class ProductCard extends StatefulWidget {
  final String image;
  final String name;
  final String category;
  final double price;
  final int stockQuantity;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final double? discount;

  const ProductCard({
    Key? key,
    required this.image,
    required this.name,
    required this.category,
    required this.price,
    required this.stockQuantity,
    required this.onTap,
    this.onAddToCart,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.discount,
  }) : super(key: key);

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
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
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Image Section
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 180,
                    color: AppColors.lightGreyBg,
                    child: Image.network(
                      widget.image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported),
                    ),
                  ),

                  /// Discount Badge
                  if (widget.discount != null && widget.discount! > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tertiary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-${widget.discount!.toInt()}%',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                  /// Favorite Button
                  Positioned(
                    top: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: widget.onFavoriteToggle,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softShadow,
                    ),
                        child: Icon(
                          widget.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: widget.isFavorite
                              ? AppColors.tertiary
                              : AppColors.darkGrey,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  /// Stock Status
                  if (widget.stockQuantity <= 0)
                    Container(
                      width: double.infinity,
                      height: 180,
                      color: Colors.black.withValues(alpha: 0.3),
                      child: Center(
                        child: Text(
                          'غير متوفر',
                          style: AppTypography.headline3.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              /// Content Section
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Category
                    Text(
                      widget.category,
                      style: AppTypography.productCategory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    /// Name
                    Text(
                      widget.name,
                      style: AppTypography.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    /// Price and Button
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${widget.price.toStringAsFixed(0)} ج.م',
                            style: AppTypography.priceStyle,
                          ),
                        ),
                        if (widget.onAddToCart != null)
                          GestureDetector(
                            onTap: widget.stockQuantity > 0
                                ? widget.onAddToCart
                                : null,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: widget.stockQuantity > 0
                                    ? AppColors.primary
                                    : AppColors.lightGrey,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.add_shopping_cart,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Search Bar مع تأثيرات احترافية
class PremiumSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final Function(String) onChanged;
  final String hintText;
  final VoidCallback? onSubmitted;

  const PremiumSearchBar({
    Key? key,
    this.controller,
    required this.onChanged,
    this.hintText = 'ابحث عن المنتجات...',
    this.onSubmitted,
  }) : super(key: key);

  @override
  State<PremiumSearchBar> createState() => _PremiumSearchBarState();
}

class _PremiumSearchBarState extends State<PremiumSearchBar> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: AppTypography.body.copyWith(
          color: AppColors.grey,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: _focusNode.hasFocus ? AppColors.primary : AppColors.grey,
        ),
        suffixIcon: widget.controller?.text.isNotEmpty ?? false
            ? GestureDetector(
                onTap: () {
                  widget.controller?.clear();
                  widget.onChanged('');
                },
                child: Icon(
                  Icons.close,
                  color: AppColors.grey,
                ),
              )
            : null,
        filled: true,
        fillColor: AppColors.lightGreyBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
      ),
    );
  }
}

/// Custom Category Chip مع تأثيرات
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? backgroundColor;

  const CategoryChip({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : Colors.transparent,
          border: Border.all(
            color: isSelected ? bgColor : AppColors.lightGrey,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.darkGrey,
          ),
        ),
      ),
    );
  }
}

/// Empty State Widget مع رسومات احترافية
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final VoidCallback? onActionPressed;
  final String? actionLabel;

  const EmptyStateWidget({
    Key? key,
    required this.icon,
    required this.title,
    this.description,
    this.onActionPressed,
    this.actionLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryLightest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: AppTypography.headline3,
            textAlign: TextAlign.center,
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description!,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ],
          if (onActionPressed != null && actionLabel != null) ...[
            const SizedBox(height: 24),
            PremiumButton(
              label: actionLabel!,
              onPressed: onActionPressed!,
              width: 200,
            ),
          ],
        ],
      ),
    );
  }
}

/// Loading Shimmer Widget
class ShimmerLoadingCard extends StatelessWidget {
  final double? width;
  final double? height;

  const ShimmerLoadingCard({
    Key? key,
    this.width,
    this.height = 200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Container(
            width: width ?? double.infinity,
            height: height,
            color: AppColors.lightGreyBg,
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 100,
                  height: 12,
                  color: AppColors.lightGreyBg,
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 16,
                  color: AppColors.lightGreyBg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Price Badge Widget
class PriceBadge extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final bool showSale;

  const PriceBadge({
    Key? key,
    required this.price,
    this.originalPrice,
    this.showSale = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (originalPrice != null && originalPrice! > price)
          Text(
            '${originalPrice!.toStringAsFixed(0)} ج.م',
            style: AppTypography.body.copyWith(
              decoration: TextDecoration.lineThrough,
              color: AppColors.grey,
            ),
          ),
        Text(
          '${price.toStringAsFixed(0)} ج.م',
          style: AppTypography.priceStyle,
        ),
      ],
    );
  }
}

