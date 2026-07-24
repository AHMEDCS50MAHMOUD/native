// lib/features/cart/presentation/screens/cart_screen.dart
// NATIV — Luxury Cart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/providers.dart';

import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';


class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart     = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: Column(children: [
          const Text('السلة', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
          Text('${cart.length} منتج', style: const TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 1)),
        ]),
        actions: [
          if (cart.isNotEmpty)
            TextButton(
              onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                backgroundColor: NativColors.blackCard,
                title: const Text('تفريغ السلة', style: TextStyle(color: NativColors.cream)),
                content: const Text('هل تريد حذف كل المنتجات؟', style: TextStyle(color: NativColors.creamMuted)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: NativColors.creamDim))),
                  TextButton(onPressed: () { notifier.clearCart(); Navigator.pop(context); },
                      child: const Text('تفريغ', style: TextStyle(color: NativColors.error))),
                ],
              )),
              child: const Text('تفريغ', style: TextStyle(color: NativColors.error, fontSize: 13)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? _EmptyCart(onShop: () => context.go(RouteNames.home))
          : Column(children: [
        Container(height: 0.5, color: NativColors.blackBorder),
        Expanded(child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: cart.length,
          separatorBuilder: (_, __) => Container(margin: const EdgeInsets.symmetric(horizontal: 20), height: 0.5, color: NativColors.blackBorder),
          itemBuilder: (_, i) {
            final item = cart[i];
            return Dismissible(
              key: ValueKey(item.product.id),
              direction: DismissDirection.endToStart,
              background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  color: NativColors.error.withOpacity(0.1),
                  child: const Icon(Icons.delete_outline, color: NativColors.error)),
              onDismissed: (_) => notifier.removeItem(item.product.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  // Image
                  ClipRRect(borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(imageUrl: item.product.imageUrl, width: 72, height: 88, fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: NativColors.blackCard),
                          errorWidget: (_, __, ___) => Container(color: NativColors.blackCard,
                              child: const Icon(Icons.image_not_supported, color: NativColors.creamDim)))),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.product.category.toUpperCase(),
                        style: const TextStyle(color: NativColors.gold, fontSize: 9, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text(item.product.name,
                        style: const TextStyle(color: NativColors.cream, fontSize: 14, fontWeight: FontWeight.w400),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Text('${item.product.price.toStringAsFixed(0)} ج',
                        style: const TextStyle(color: NativColors.goldLight, fontSize: 14, fontWeight: FontWeight.w300)),
                  ])),
                  // Qty Controls
                  Column(children: [
                    _QtyBtn(icon: Icons.add, onTap: () => notifier.updateQuantity(item.product.id, item.quantity + 1)),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('${item.quantity}', style: const TextStyle(color: NativColors.cream, fontSize: 16, fontWeight: FontWeight.w300))),
                    _QtyBtn(icon: Icons.remove, onTap: () => notifier.updateQuantity(item.product.id, item.quantity - 1)),
                  ]),
                ]),
              ),
            );
          },
        )),

        // ── Order Summary ──────────────────────────────
        Container(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
          decoration: const BoxDecoration(
              color: NativColors.blackCard,
              border: Border(top: BorderSide(color: NativColors.blackBorder, width: 0.5))),
          child: Column(children: [
            // Items total
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('المنتجات', style: TextStyle(color: NativColors.creamDim, fontSize: 13)),
              Text('${cart.fold(0, (s, i) => s + i.quantity)} قطعة', style: const TextStyle(color: NativColors.creamMuted, fontSize: 13)),
            ]),
            const SizedBox(height: 6),
            // Total
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('الإجمالي', style: TextStyle(color: NativColors.cream, fontSize: 16, fontWeight: FontWeight.w500)),
              Text('${ref.read(cartProvider.notifier).total.toStringAsFixed(0)} جنيه',
                  style: const TextStyle(color: NativColors.goldLight, fontSize: 20, fontWeight: FontWeight.w300)),
            ]),
            const SizedBox(height: 16),
            // Checkout button
            GestureDetector(
              onTap: () => context.push(RouteNames.checkout),
              child: Container(height: 52,
                  decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(10)),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FaIcon(FontAwesomeIcons.whatsapp, color: Color(0xFF075E54), size: 20),
                    SizedBox(width: 8),
                    Text('تأكيد الطلب', style: TextStyle(color: NativColors.black, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 1)),
                  ])),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(width: 30, height: 30,
          decoration: BoxDecoration(border: Border.all(color: NativColors.blackBorder, width: 0.5), borderRadius: BorderRadius.circular(6)),
          child: Icon(icon, size: 14, color: NativColors.creamMuted)));
}

class _EmptyCart extends StatelessWidget {
  final VoidCallback onShop;
  const _EmptyCart({required this.onShop});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 80, height: 80,
          decoration: BoxDecoration(border: Border.all(color: NativColors.blackBorder, width: 0.5), shape: BoxShape.circle),
          child: const Icon(Icons.shopping_bag_outlined, size: 36, color: NativColors.creamDim)),
      const SizedBox(height: 20),
      const Text('السلة فارغة', style: TextStyle(color: NativColors.creamMuted, fontSize: 16, letterSpacing: 1)),
      const SizedBox(height: 8),
      const Text('أضف منتجات للسلة لتبدأ التسوق', style: TextStyle(color: NativColors.creamDim, fontSize: 13)),
      const SizedBox(height: 28),
      GestureDetector(
          onTap: onShop,
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
              decoration: BoxDecoration(border: Border.all(color: NativColors.gold, width: 0.5), borderRadius: BorderRadius.circular(10)),
              child: const Text('تسوق الآن', style: TextStyle(color: NativColors.gold, fontSize: 14, letterSpacing: 1)))),
    ]),
  );
}
