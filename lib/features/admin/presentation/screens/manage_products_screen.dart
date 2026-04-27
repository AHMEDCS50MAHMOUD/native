// ============================================================
// lib/features/admin/presentation/screens/manage_products_screen.dart
// ============================================================
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router.dart' show RouteNames;

class ManageProductsScreen extends ConsumerWidget {
  const ManageProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة المنتجات')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.adminAddProduct),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addProduct),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطأ: $e')),
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text(AppStrings.noProducts));
          }
          return ListView.builder(
            itemCount: products.length,
            padding: const EdgeInsets.only(bottom: 80),
            itemBuilder: (_, i) {
              final p = products[i];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(p.imageUrl,
                      width: 50, height: 50, fit: BoxFit.cover),
                ),
                title: Text(p.name),
                subtitle: Text('${p.price.toStringAsFixed(0)} جنيه'),
                trailing: PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Text('حذف', style: TextStyle(color: Colors.red))),
                  ],
                  onSelected: (val) async {
                    if (val == 'edit') {
                      context.push('/admin/dashboard/products/edit/${p.id}');
                    } else if (val == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('تأكيد الحذف'),
                          content: Text('هل تريد حذف "${p.name}"؟'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text(AppStrings.cancel)),
                            FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red),
                                child: const Text(AppStrings.delete)),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref
                            .read(deleteProductUseCaseProvider)
                            .call(p.id);
                      }
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}