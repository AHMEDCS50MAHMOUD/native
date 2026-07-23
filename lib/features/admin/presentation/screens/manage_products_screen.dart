// lib/features/admin/presentation/screens/manage_products_screen.dart
// NATIV — Luxury Manage Products

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';

class ManageProductsScreen extends ConsumerWidget {
  const ManageProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsApiProvider);

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: const Text('المنتجات', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
        actions: [
          GestureDetector(
              onTap: () => context.push(RouteNames.adminAddProduct),
              child: Container(margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(8)),
                  child: const Text('+ إضافة', style: TextStyle(color: NativColors.black, fontSize: 12, fontWeight: FontWeight.w600)))),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1)),
        error: (e, _) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.cloud_off_outlined, size: 48, color: NativColors.creamDim),
          const SizedBox(height: 12),
          const Text('تعذر تحميل المنتجات', style: TextStyle(color: NativColors.creamMuted)),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => ref.invalidate(productsApiProvider), child: const Text('إعادة المحاولة')),
        ])),
        data: (products) {
          if (products.isEmpty) return const Center(
              child: Text(AppStrings.noProducts, style: TextStyle(color: NativColors.creamMuted)));
          return RefreshIndicator(color: NativColors.gold, backgroundColor: NativColors.blackCard,
            onRefresh: () async => ref.invalidate(productsApiProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = products[i];
                return Container(
                  decoration: BoxDecoration(color: NativColors.blackCard, borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: NativColors.blackBorder, width: 0.5)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                    leading: ClipRRect(borderRadius: BorderRadius.circular(8),
                        child: Image.network(p.imageUrl, width: 56, height: 56, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 56, height: 56, color: NativColors.blackSoft,
                                child: const Icon(Icons.image_not_supported, color: NativColors.creamDim, size: 20)))),
                    title: Text(p.name, style: const TextStyle(color: NativColors.cream, fontSize: 13, fontWeight: FontWeight.w400)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${p.price.toStringAsFixed(0)} ج', style: const TextStyle(color: NativColors.goldLight, fontSize: 13)),
                      Row(children: [
                        Container(width: 5, height: 5, margin: const EdgeInsets.only(left: 5),
                            decoration: BoxDecoration(color: p.isAvailable ? NativColors.success : NativColors.error, shape: BoxShape.circle)),
                        Text(p.isAvailable ? 'متاح' : 'غير متاح', style: TextStyle(color: p.isAvailable ? NativColors.success : NativColors.error, fontSize: 11)),
                      ]),
                    ]),
                    trailing: PopupMenuButton(
                      color: NativColors.blackCard,
                      icon: const Icon(Icons.more_vert, color: NativColors.creamDim, size: 18),
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('تعديل', style: TextStyle(color: NativColors.cream))),
                        const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(color: NativColors.error))),
                      ],
                      onSelected: (val) async {
                        if (val == 'edit') {
                          context.push('/admin/dashboard/products/edit/${p.id}');
                        } else if (val == 'delete') {
                          final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                            backgroundColor: NativColors.blackCard,
                            title: const Text('تأكيد الحذف', style: TextStyle(color: NativColors.cream)),
                            content: Text('هل تريد حذف "${p.name}"؟', style: const TextStyle(color: NativColors.creamMuted)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء', style: TextStyle(color: NativColors.creamDim))),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف', style: TextStyle(color: NativColors.error))),
                            ],
                          ));
                          if (confirm == true) {
                            await ref.read(deleteProductProvider).call(p.id);
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تم حذف المنتج'), backgroundColor: NativColors.blackCard));
                          }
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}