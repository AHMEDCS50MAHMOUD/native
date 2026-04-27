// lib/core/router/app_router.dart
// ✅ Fix 1: ProductDetailScreen مش undefined — معرّفة صح
// ✅ Fix 2: nested routes مظبوطة (path بدون leading slash)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../di/providers.dart';

// ─── Route Names ──────────────────────────────────────────────
class RouteNames {
  RouteNames._();
  static const home = '/';
  static const productDetail = '/product/:id';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const adminLogin = '/admin/login';
  static const adminDashboard = '/admin/dashboard';
  static const adminProducts = '/admin/dashboard/products';
  static const adminAddProduct = '/admin/dashboard/products/add';
}

// ─── Router Provider ──────────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(adminAuthProvider);

  return GoRouter(
    initialLocation: RouteNames.home,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAdminRoute = state.matchedLocation.startsWith('/admin') &&
          state.matchedLocation != RouteNames.adminLogin;

      if (isAdminRoute && !isLoggedIn) return RouteNames.adminLogin;
      if (state.matchedLocation == RouteNames.adminLogin && isLoggedIn) {
        return RouteNames.adminDashboard;
      }
      return null;
    },
    routes: [
      GoRoute(path: RouteNames.home, builder: (_, __) => const HomeScreen()),

      // ✅ Fix: ProductDetailScreen معرّفة وبتاخد productId
      GoRoute(
        path: RouteNames.productDetail,
        builder: (_, state) =>
            ProductDetailScreen(productId: state.pathParameters['id']!),
      ),

      GoRoute(path: RouteNames.cart, builder: (_, __) => const CartScreen()),
      GoRoute(path: RouteNames.checkout, builder: (_, __) => const CheckoutScreen()),
      GoRoute(path: RouteNames.adminLogin, builder: (_, __) => const LoginScreen()),

      GoRoute(
        path: RouteNames.adminDashboard,
        builder: (_, __) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'products', // ✅ بدون / في الـ nested routes
            builder: (_, __) => const ManageProductsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, __) => const AddEditProductScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                builder: (_, state) =>
                    AddEditProductScreen(productId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

// ════════════════════════════════════════════════════════════════
// Placeholder Screens — استبدلهم بالملفات الحقيقية
// ════════════════════════════════════════════════════════════════

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'الرئيسية', icon: Icons.home_outlined);
}

/// ✅ Fix: ProductDetailScreen كانت missing — دي الـ definition
class ProductDetailScreen extends StatelessWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تفاصيل المنتج')),
    body: Center(child: Text('Product ID: $productId')),
  );
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'السلة', icon: Icons.shopping_cart_outlined);
}

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'تأكيد الطلب', icon: Icons.check_circle_outline);
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'تسجيل دخول المالك', icon: Icons.lock_outline);
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'لوحة التحكم', icon: Icons.dashboard_outlined);
}

class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _Placeholder(title: 'إدارة المنتجات', icon: Icons.inventory_2_outlined);
}

class AddEditProductScreen extends StatelessWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});
  @override
  Widget build(BuildContext context) => _Placeholder(
    title: productId != null ? 'تعديل منتج' : 'إضافة منتج',
    icon: Icons.add_circle_outline,
  );
}

class _Placeholder extends StatelessWidget {
  final String title;
  final IconData icon;
  const _Placeholder({required this.title, required this.icon});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 20, color: Colors.grey)),
        ],
      ),
    ),
  );
}