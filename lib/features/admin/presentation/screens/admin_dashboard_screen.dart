// ============================================================
// lib/features/admin/presentation/screens/admin_dashboard_screen.dart
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';

import '../../../../core/router/app_router.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsStreamProvider);
    final auth = ref.watch(firebaseAuthProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.adminDashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: AppStrings.logout,
            onPressed: () async {
              await auth.signOut();
              if (context.mounted) context.go(RouteNames.adminLogin);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Stats cards
          productsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('خطأ: $e'),
            data: (products) => Row(
              children: [
                _StatCard(
                  label: 'إجمالي المنتجات',
                  value: '${products.length}',
                  icon: Icons.inventory_2_outlined,
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'متاح للبيع',
                  value: '${products.where((p) => p.isAvailable).length}',
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions
          const Text('الإجراءات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _ActionTile(
            icon: Icons.inventory_2_outlined,
            title: 'إدارة المنتجات',
            subtitle: 'إضافة وتعديل وحذف المنتجات',
            onTap: () => context.push(RouteNames.adminProducts),
          ),
          _ActionTile(
            icon: Icons.add_circle_outline,
            title: 'إضافة منتج جديد',
            subtitle: 'أضف منتجاً جديداً للمتجر',
            onTap: () => context.push(RouteNames.adminAddProduct),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
        required this.value,
        required this.icon,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: color)),
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile(
      {required this.icon,
        required this.title,
        required this.subtitle,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
