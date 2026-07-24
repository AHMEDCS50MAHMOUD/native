// lib/core/router/app_router_final.dart — Final with all screens
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/customer_login_screen.dart';
import '../../features/products/presentation/screens/home_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/orders/presentation/screens/checkout_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/orders/presentation/screens/orders_history_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/manage_products_screen.dart';
import '../../features/admin/presentation/screens/add_edit_product_screen.dart';
import '../../features/splash/presentation/screens/onboarding_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../di/providers.dart';
import '../widgets/bottom_nav.dart';

class RouteNames {
  RouteNames._();
  static const splash          = '/splash';
  static const onboarding      = '/onboarding';
  static const home            = '/';
  static const productDetail   = '/product/:id';
  static const cart            = '/cart';
  static const checkout        = '/checkout';
  static const ordersHistory   = '/orders-history';
  static const profile         = '/profile';
  static const login           = '/login';
  static const adminLogin      = '/admin/login';
  static const adminDashboard  = '/admin/dashboard';
  static const adminProducts   = '/admin/dashboard/products';
  static const adminAddProduct = '/admin/dashboard/products/add';
  static const adminOrders     = '/admin/dashboard/orders';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(adminAuthProvider);

  return GoRouter(
    initialLocation: kIsWeb ? RouteNames.adminDashboard : RouteNames.splash,
    
    redirect: (context, state) {
      if (authState.isLoading) return null;

      final isLoggedIn   = authState.valueOrNull != null;
      final loc          = state.matchedLocation;
      final isAdminRoute = loc.startsWith('/admin');
      
      // مسارات مسموحة بدون تسجيل دخول في الموبايل
      final isPublicRoute = loc == RouteNames.login || 
                           loc == RouteNames.splash || 
                           loc == RouteNames.onboarding;

      // 1. حماية الموبايل من الدخول للأدمن
      if (!kIsWeb && isAdminRoute) return RouteNames.home;

      // 2. حماية الويب من الخروج للموبايل
      if (kIsWeb && !isAdminRoute) return RouteNames.adminDashboard;

      // 3. فرض تسجيل الدخول للعميل (الموبايل)
      if (!kIsWeb && !isLoggedIn && !isPublicRoute) {
        return RouteNames.login;
      }

      // 4. توجيه لصفحة تسجيل الدخول للأدمن لو مش مسجل
      if (isAdminRoute && loc != RouteNames.adminLogin && !isLoggedIn) {
        return RouteNames.adminLogin;
      }

      // 5. لو سجلت دخول وأنت في صفحة اللوجين، رجعك للمكان المناسب
      if (isLoggedIn && (loc == RouteNames.login || loc == RouteNames.adminLogin)) {
        return kIsWeb ? RouteNames.adminDashboard : RouteNames.home;
      }
      
      return null;
    },
    routes: [
      GoRoute(path: RouteNames.splash,     builder: (_, __) => const SplashScreen()),
      GoRoute(path: RouteNames.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: RouteNames.login,      builder: (_, __) => const CustomerLoginScreen()),

      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: RouteNames.home,          builder: (_, __) => const HomeScreen()),
          GoRoute(path: RouteNames.cart,          builder: (_, __) => const CartScreen()),
          GoRoute(path: RouteNames.checkout,      builder: (_, __) => const CheckoutScreen()),
          GoRoute(path: RouteNames.ordersHistory, builder: (_, __) => const OrdersHistoryScreen()),
          GoRoute(path: RouteNames.profile,       builder: (_, __) => const ProfileScreen()),
          GoRoute(
            path: RouteNames.productDetail,
            builder: (_, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
          ),
        ],
      ),

      GoRoute(path: RouteNames.adminLogin, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: RouteNames.adminDashboard,
        builder: (_, __) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'products',
            builder: (_, __) => const ManageProductsScreen(),
            routes: [
              GoRoute(path: 'add',      builder: (_, __) => const AddEditProductScreen()),
              GoRoute(path: 'edit/:id', builder: (_, state) =>
                  AddEditProductScreen(productId: state.pathParameters['id'])),
            ],
          ),
          GoRoute(path: 'orders', builder: (_, __) => const OrdersScreen()),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(child: Text('الصفحة غير موجودة',
          style: const TextStyle(color: Colors.white))),
    ),
  );
});
