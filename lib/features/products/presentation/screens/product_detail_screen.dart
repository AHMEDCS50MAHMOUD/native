// lib/features/products/presentation/screens/product_detail_screen.dart
// NATIV — Luxury Product Detail
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/providers.dart';

import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productByIdProvider(widget.productId));
    return Scaffold(
      backgroundColor: NativColors.black,
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1)),
        error: (e, _) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 48, color: NativColors.creamDim),
          const SizedBox(height: 12),
          const Text('تعذر تحميل المنتج', style: TextStyle(color: NativColors.creamMuted)),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => ref.invalidate(productByIdProvider(widget.productId)), child: const Text('إعادة المحاولة')),
        ])),
        data: (product) => Stack(children: [
          _Body(product: product, qty: _qty, onQtyChanged: (v) => setState(() => _qty = v)),
          // Bottom bar
          Positioned(bottom: 0, left: 0, right: 0,
              child: _BottomBar(product: product, qty: _qty)),
        ]),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final Product product; final int qty; final ValueChanged<int> onQtyChanged;
  const _Body({required this.product, required this.qty, required this.onQtyChanged});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(slivers: [
      // ── Image ──────────────────────────────────────────────
      SliverAppBar(
        expandedHeight: 420,
        pinned: true,
        backgroundColor: NativColors.black,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
                decoration:  BoxDecoration(color: NativColors.blackCard, shape: BoxShape.circle,
                    border: Border.all(color: NativColors.blackBorder)),
                child: const Icon(Icons.arrow_back_ios_new, size: 14, color: NativColors.cream)),
          ),
        ),
        flexibleSpace: FlexibleSpaceBar(
          background: Stack(fit: StackFit.expand, children: [
            CachedNetworkImage(
              imageUrl: product.imageUrl, fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: NativColors.blackCard),
              errorWidget: (_, __, ___) => Container(color: NativColors.blackCard,
                  child: const Icon(Icons.image_not_supported, color: NativColors.creamDim, size: 48)),
            ),
            // Gradient overlay bottom
            Positioned(bottom: 0, left: 0, right: 0,
                child: Container(height: 100,
                    decoration: BoxDecoration(gradient: LinearGradient(
                        begin: Alignment.bottomCenter, end: Alignment.topCenter,
                        colors: [NativColors.black, NativColors.black.withOpacity(0)])))),
          ]),
        ),
      ),

      // ── Content ────────────────────────────────────────────
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Category
          Text(product.category.toUpperCase(),
              style: const TextStyle(color: NativColors.gold, fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),

          // Name + Price row
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(product.name,
                style: const TextStyle(color: NativColors.cream, fontSize: 22, fontWeight: FontWeight.w300, height: 1.3))),
            const SizedBox(width: 12),
            Text('${product.price.toStringAsFixed(0)} ج',
                style: const TextStyle(color: NativColors.goldLight, fontSize: 22, fontWeight: FontWeight.w300)),
          ]),
          const SizedBox(height: 12),

          // Stock badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: product.stockQuantity > 0 ? NativColors.success.withOpacity(0.1) : NativColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: product.stockQuantity > 0 ? NativColors.success.withOpacity(0.3) : NativColors.error.withOpacity(0.3), width: 0.5),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(
                  color: product.stockQuantity > 0 ? NativColors.success : NativColors.error, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(product.stockQuantity > 0 ? 'متاح — ${product.stockQuantity} قطعة' : 'غير متاح',
                  style: TextStyle(fontSize: 12, color: product.stockQuantity > 0 ? NativColors.success : NativColors.error)),
            ]),
          ),

          // Divider
          Container(margin: const EdgeInsets.symmetric(vertical: 20), height: 0.5, color: NativColors.blackBorder),

          // Description
          if (product.description.isNotEmpty) ...[
            const Text('التفاصيل', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 3)),
            const SizedBox(height: 10),
            Text(product.description,
                style: const TextStyle(color: NativColors.creamMuted, fontSize: 14, height: 1.8, fontWeight: FontWeight.w300)),
            Container(margin: const EdgeInsets.symmetric(vertical: 20), height: 0.5, color: NativColors.blackBorder),
          ],

          // Qty
          const Text('الكمية', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 3)),
          const SizedBox(height: 12),
          Row(children: [
            _QtyBtn(icon: Icons.remove, onTap: () { if (qty > 1) onQtyChanged(qty - 1); }),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('$qty', style: const TextStyle(color: NativColors.cream, fontSize: 20, fontWeight: FontWeight.w300))),
            _QtyBtn(icon: Icons.add, onTap: () { if (qty < product.stockQuantity) onQtyChanged(qty + 1); }),
          ]),
        ]),
      )),
    ]);
  }
}

class _BottomBar extends ConsumerWidget {
  final Product product; final int qty;
  const _BottomBar({required this.product, required this.qty});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
    decoration: const BoxDecoration(color: NativColors.blackCard,
        border: Border(top: BorderSide(color: NativColors.blackBorder, width: 0.5))),
    child: Row(children: [
      // Total
      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const Text('الإجمالي', style: TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 1)),
        Text('${(product.price * qty).toStringAsFixed(0)} ج',
            style: const TextStyle(color: NativColors.goldLight, fontSize: 18, fontWeight: FontWeight.w300)),
      ]),
      const SizedBox(width: 20),
      // Add to cart
      Expanded(child: GestureDetector(
        onTap: product.stockQuantity > 0 ? () {
          for (var i = 0; i < qty; i++) {
            ref.read(cartProvider.notifier).addItem(product);
          }
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('تمت إضافة $qty × ${product.name}'),
            backgroundColor: NativColors.blackCard,
            duration: const Duration(seconds: 1),
          ));
          context.push(RouteNames.cart);
        } : null,
        child: Container(height: 50,
            decoration: BoxDecoration(
                color: product.stockQuantity > 0 ? NativColors.gold : NativColors.blackBorder,
                borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.shopping_bag_outlined, color: product.stockQuantity > 0 ? NativColors.black : NativColors.creamDim, size: 18),
              const SizedBox(width: 8),
              Text(product.stockQuantity > 0 ? 'أضف للسلة' : 'غير متاح',
                  style: TextStyle(color: product.stockQuantity > 0 ? NativColors.black : NativColors.creamDim,
                      fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
            ])),
      )),
    ]),
  );
}

class _QtyBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 38, height: 38,
        decoration: BoxDecoration(
            border: Border.all(color: NativColors.blackBorder, width: 0.5),
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16, color: NativColors.creamMuted)),
  );
}