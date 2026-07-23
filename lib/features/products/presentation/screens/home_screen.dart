// lib/features/products/presentation/screens/home_screen.dart
// NATIV — Luxury Home Screen
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync   = ref.watch(productsApiProvider);
    final categoriesAsync = ref.watch(categoriesApiProvider);
    final cartCount = ref.watch(cartProvider.select((c) => c.fold(0, (s, i) => s + i.quantity)));

    return Scaffold(
      backgroundColor: NativColors.black,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: NativColors.black,
          title: const Text('NATIV', style: TextStyle(color: NativColors.gold, fontSize: 20, fontWeight: FontWeight.w300, letterSpacing: 8)),
          actions: [
            Stack(children: [
              IconButton(icon: const Icon(Icons.shopping_bag_outlined, color: NativColors.cream), onPressed: () => context.push(RouteNames.cart)),
              if (cartCount > 0) Positioned(right: 8, top: 8,
                  child: Container(width: 16, height: 16,
                      decoration: const BoxDecoration(color: NativColors.gold, shape: BoxShape.circle),
                      child: Center(child: Text('$cartCount', style: const TextStyle(fontSize: 9, color: NativColors.black, fontWeight: FontWeight.bold))))),
            ]),
            const SizedBox(width: 4),
          ],
        ),

        // Hero Banner
        SliverToBoxAdapter(child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          height: 180,
          decoration: BoxDecoration(color: NativColors.blackCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: NativColors.blackBorder, width: 0.5)),
          child: Stack(children: [
            Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 3,
                decoration: const BoxDecoration(color: NativColors.gold,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16))))),
            const Padding(padding: EdgeInsets.fromLTRB(24, 28, 24, 28),
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('NEW COLLECTION', style: TextStyle(color: NativColors.gold, fontSize: 11, letterSpacing: 4, fontWeight: FontWeight.w500)),
                     SizedBox(height: 8),
                     Text('أحدث صيحات\nالموضة لهذا الموسم', style: TextStyle(color: NativColors.cream, fontSize: 22, fontWeight: FontWeight.w300, height: 1.3)),
                     SizedBox(height: 16),
                    Row(children: [
                      Text('تسوق الآن', style: TextStyle(color: NativColors.gold, fontSize: 13, letterSpacing: 1)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, color: NativColors.gold, size: 14),
                    ]),
                  ]),
                )),
          ]),
        )),

        // Search
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
            style: const TextStyle(color: NativColors.cream),
            decoration: InputDecoration(
              hintText: 'ابحث في المنتجات...',
              prefixIcon: const Icon(Icons.search, size: 20, color: NativColors.creamDim),
              suffixIcon: ref.watch(searchQueryProvider).isNotEmpty
                  ? IconButton(icon: const Icon(Icons.close, size: 16, color: NativColors.creamDim),
                  onPressed: () => ref.read(searchQueryProvider.notifier).state = '')
                  : null,
            ),
          ),
        )),

        // Categories
        SliverToBoxAdapter(child: categoriesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (cats) => cats.isEmpty ? const SizedBox.shrink() : SizedBox(height: 48,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  children: [
                    _CatChip(label: 'الكل', selected: ref.watch(selectedCategoryProvider) == null,
                        onTap: () => ref.read(selectedCategoryProvider.notifier).state = null),
                    ...cats.map((c) => _CatChip(label: c, selected: ref.watch(selectedCategoryProvider) == c,
                        onTap: () => ref.read(selectedCategoryProvider.notifier).state = c)),
                  ])),
        )),

        // Section Title
        const SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('المنتجات', style: TextStyle(color: NativColors.cream, fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 1)),
            Text('PRODUCTS', style: TextStyle(color: NativColors.gold, fontSize: 10, letterSpacing: 3)),
          ]),
        )),

        // Grid
        productsAsync.when(
          loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: NativColors.gold))),
          error: (e, _) => SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.cloud_off_outlined, size: 56, color: NativColors.creamDim),
            const SizedBox(height: 12),
            const Text('تعذر الاتصال', style: TextStyle(color: NativColors.creamMuted)),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: () => ref.invalidate(productsApiProvider), icon: const Icon(Icons.refresh, size: 16), label: const Text('إعادة المحاولة')),
          ]))),
          data: (products) => products.isEmpty
              ? const SliverFillRemaining(child: Center(child: Text('لا توجد منتجات', style: TextStyle(color: NativColors.creamMuted))))
              : SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.68),
                delegate: SliverChildBuilderDelegate((_, i) => _ProductCard(product: products[i]), childCount: products.length),
              )),
        ),
      ]),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;
  const _ProductCard({required this.product});
  @override
  Widget build(BuildContext context, WidgetRef ref) => GestureDetector(
    onTap: () => context.push('/product/${product.id}'),
    child: Container(
      decoration: BoxDecoration(color: NativColors.blackCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: NativColors.blackBorder, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Stack(fit: StackFit.expand, children: [
              CachedNetworkImage(imageUrl: product.imageUrl, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: NativColors.blackSoft),
                  errorWidget: (_, __, ___) => Container(color: NativColors.blackSoft, child: const Icon(Icons.image_not_supported, color: NativColors.creamDim))),
              if (!product.isAvailable) Container(color: Colors.black54, child: const Center(child: Text('نفذت الكمية', style: TextStyle(color: NativColors.creamMuted, fontSize: 12, letterSpacing: 1)))),
              if (product.isAvailable) Positioned(bottom: 8, right: 8,
                  child: GestureDetector(
                      onTap: () {
                        ref.read(cartProvider.notifier).addItem(product);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الإضافة: ${product.name}'), backgroundColor: NativColors.blackCard, duration: const Duration(seconds: 1)));
                      },
                      child: Container(width: 32, height: 32,
                          decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.add, color: NativColors.black, size: 18)))),
            ]))),
        Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.category, style: const TextStyle(color: NativColors.gold, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(product.name, style: const TextStyle(color: NativColors.cream, fontSize: 13, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Text('${product.price.toStringAsFixed(0)} ج', style: const TextStyle(color: NativColors.goldLight, fontSize: 14, fontWeight: FontWeight.w600)),
        ])),
      ]),
    ),
  );
}

class _CatChip extends StatelessWidget {
  final String label; final bool selected; final VoidCallback onTap;
  const _CatChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: selected ? NativColors.gold : NativColors.blackCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? NativColors.gold : NativColors.blackBorder, width: 0.5)),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(color: selected ? NativColors.black : NativColors.creamMuted, fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.normal))),
  );
}