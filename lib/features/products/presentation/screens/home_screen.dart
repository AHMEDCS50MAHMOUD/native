// lib/features/products/presentation/screens/home_screen.dart
// NATIV — Luxury Home Screen
import 'dart:async';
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
        // ── App Bar ──────────────────────────────────────────
        SliverAppBar(
          floating: true,
          pinned: true,
          backgroundColor: NativColors.black,
          elevation: 0,
          title: const Text('NATIV', style: TextStyle(color: NativColors.gold, fontSize: 22, fontWeight: FontWeight.w200, letterSpacing: 10)),
          actions: [
            IconButton(
              icon: const Icon(Icons.search, color: NativColors.cream, size: 22),
              onPressed: () {},
            ),
            Stack(children: [
              IconButton(icon: const Icon(Icons.shopping_bag_outlined, color: NativColors.cream, size: 22), onPressed: () => context.push(RouteNames.cart)),
              if (cartCount > 0) Positioned(right: 6, top: 6,
                  child: Container(width: 16, height: 16,
                      decoration: const BoxDecoration(color: NativColors.gold, shape: BoxShape.circle),
                      child: Center(child: Text('$cartCount', style: const TextStyle(fontSize: 9, color: NativColors.black, fontWeight: FontWeight.bold))))),
            ]),
            const SizedBox(width: 8),
          ],
        ),

        // ── Latest Products Slider (As requested) ─────────────
        SliverToBoxAdapter(
          child: productsAsync.when(
            loading: () => Container(height: 250, margin: const EdgeInsets.all(16), decoration: BoxDecoration(color: NativColors.blackCard, borderRadius: BorderRadius.circular(16)), child: const Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1))),
            error: (_, __) => const SizedBox.shrink(),
            data: (products) {
              if (products.isEmpty) return const SizedBox.shrink();
              // جلب آخر 3 منتجات مضافة وترتيبها
              final latest = products.toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              final top3 = latest.take(3).toList();
              return _LatestProductsSlider(products: top3);
            },
          ),
        ),

        // ── Search Bar ───────────────────────────────────────
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
            style: const TextStyle(color: NativColors.cream),
            decoration: InputDecoration(
              hintText: 'ابحث في الموديلات...',
              prefixIcon: const Icon(Icons.search, size: 20, color: NativColors.creamDim),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              suffixIcon: ref.watch(searchQueryProvider).isNotEmpty
                  ? IconButton(icon: const Icon(Icons.close, size: 16, color: NativColors.creamDim),
                  onPressed: () => ref.read(searchQueryProvider.notifier).state = '')
                  : null,
            ),
          ),
        )),

        // ── Categories ───────────────────────────────────────
        SliverToBoxAdapter(child: categoriesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (cats) => cats.isEmpty ? const SizedBox.shrink() : SizedBox(height: 56,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  children: [
                    _CatChip(label: 'الكل', selected: ref.watch(selectedCategoryProvider) == null,
                        onTap: () => ref.read(selectedCategoryProvider.notifier).state = null),
                    ...cats.map((c) => _CatChip(label: c, selected: ref.watch(selectedCategoryProvider) == c,
                        onTap: () => ref.read(selectedCategoryProvider.notifier).state = c)),
                  ])),
        )),

        // ── Section Title ────────────────────────────────────
        const SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('المنتجات', style: TextStyle(color: NativColors.cream, fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 1)),
            Text('PRODUCTS', style: TextStyle(color: NativColors.gold, fontSize: 9, letterSpacing: 3)),
          ]),
        )),

        // ── Product Grid ─────────────────────────────────────
        productsAsync.when(
          loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1))),
          error: (e, _) => SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.cloud_off_outlined, size: 56, color: NativColors.creamDim),
            const SizedBox(height: 12),
            const Text('تعذر تحميل البيانات', style: TextStyle(color: NativColors.creamMuted)),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: () => ref.invalidate(productsApiProvider), child: const Text('إعادة المحاولة')),
          ]))),
          data: (products) => products.isEmpty
              ? const SliverFillRemaining(child: Center(child: Text('لا توجد منتجات حالياً', style: TextStyle(color: NativColors.creamMuted))))
              : SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.68),
                delegate: SliverChildBuilderDelegate((_, i) => _ProductCard(product: products[i]), childCount: products.length),
              )),
        ),
      ]),
    );
  }
}

// ── Latest Products Slider (Auto-animated) ───────────────────
class _LatestProductsSlider extends StatefulWidget {
  final List<Product> products;
  const _LatestProductsSlider({required this.products});

  @override
  State<_LatestProductsSlider> createState() => _LatestProductsSliderState();
}

class _LatestProductsSliderState extends State<_LatestProductsSlider> {
  late final PageController _controller;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.9, initialPage: 0);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_controller.hasClients) return;
      int next = _currentPage + 1;
      if (next >= widget.products.length) next = 0;
      _controller.animateToPage(next, duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() { _timer?.cancel(); _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(height: 250,
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.products.length,
          onPageChanged: (i) => setState(() => _currentPage = i),
          itemBuilder: (context, i) {
            final p = widget.products[i];
            return GestureDetector(
              onTap: () => context.push('/product/${p.id}'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  color: NativColors.blackCard,
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(p.imageUrl),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5))
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(p.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      Text('${p.price.toStringAsFixed(0)} جنيه', style: const TextStyle(color: NativColors.goldLight, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      // Indicators (Inspired by the Bookia dots)
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(widget.products.length, (index) => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: _currentPage == index ? 32 : 10, // Active dot is wider like a bar
        height: 5,
        decoration: BoxDecoration(
          color: _currentPage == index ? NativColors.gold : const Color(0xFFD9D9D9).withOpacity(0.2), 
          borderRadius: BorderRadius.circular(2.5)
        ),
      ))),
      const SizedBox(height: 12),
    ]);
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
