// lib/core/widgets/bottom_nav.dart
// NATIV — BottomNavBar widget + MainShell
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../di/providers.dart';
import '../router/app_router_final.dart';
import '../theme/app_theme.dart';

final bottomNavIndexProvider = StateProvider<int>((_) => 0);

class BottomNavBar extends ConsumerWidget {
  final String currentRoute;
  final bool isAdmin;
  const BottomNavBar({super.key, required this.currentRoute, this.isAdmin = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(
        cartProvider.select((c) => c.fold(0, (s, i) => s + i.quantity)));

    // ✅ تخصيص ألوان مختلفة لكل مكان (Where I am)
    final customerTabs = [
      _Tab(
        icon: Icons.home_outlined, 
        activeIcon: Icons.home, 
        label: 'الرئيسية', 
        route: RouteNames.home,
        activeColor: NativColors.gold,
      ),
      _Tab(
        icon: Icons.shopping_bag_outlined, 
        activeIcon: Icons.shopping_bag, 
        label: 'السلة', 
        route: RouteNames.cart, 
        badge: cartCount,
        activeColor: NativColors.goldLight,
      ),
      _Tab(
        icon: Icons.receipt_long_outlined, 
        activeIcon: Icons.receipt_long, 
        label: 'طلباتي', 
        route: RouteNames.ordersHistory,
        activeColor: NativColors.success, // لون أخضر للطلبات
      ),
      _Tab(
        icon: Icons.person_outline, 
        activeIcon: Icons.person, 
        label: 'حسابي', 
        route: RouteNames.profile,
        activeColor: const Color(0xFFC9A84C), // ذهبي للبروفايل
      ),
    ];

    final adminTabs = [
      _Tab(
        icon: Icons.dashboard_outlined, 
        activeIcon: Icons.dashboard, 
        label: 'لوحة التحكم', 
        route: RouteNames.adminDashboard,
        activeColor: NativColors.gold,
      ),
      _Tab(
        icon: Icons.inventory_2_outlined, 
        activeIcon: Icons.inventory_2, 
        label: 'المنتجات', 
        route: RouteNames.adminProducts,
        activeColor: NativColors.goldLight,
      ),
      _Tab(
        icon: Icons.receipt_outlined, 
        activeIcon: Icons.receipt, 
        label: 'الطلبات', 
        route: RouteNames.adminOrders,
        activeColor: NativColors.success, // أخضر للطلبات الواردة
      ),
      _Tab(
        icon: Icons.logout, 
        activeIcon: Icons.logout, 
        label: 'خروج', 
        route: RouteNames.adminLogin,
        activeColor: NativColors.error, // أحمر لتسجيل الخروج
      ),
    ];

    final tabs = isAdmin ? adminTabs : customerTabs;

    int currentIndex = 0;
    for (int i = 0; i < tabs.length; i++) {
      if (currentRoute == tabs[i].route || (tabs[i].route != '/' && currentRoute.startsWith(tabs[i].route))) { 
        currentIndex = i; 
        break; 
      }
    }

    return Container(
      decoration: const BoxDecoration(
          color: NativColors.blackCard,
          border: Border(top: BorderSide(color: NativColors.blackBorder, width: 0.5))),
      child: SafeArea(child: SizedBox(height: 60,
          child: Row(children: List.generate(tabs.length, (i) {
            final tab      = tabs[i];
            final isActive = currentIndex == i;
            return Expanded(child: GestureDetector(
              onTap: () {
                ref.read(bottomNavIndexProvider.notifier).state = i;
                if (tab.route == RouteNames.adminLogin && isAdmin) {
                  ref.read(firebaseAuthProvider).signOut();
                  context.go(RouteNames.adminLogin);
                } else {
                  context.go(tab.route);
                }
              },
              behavior: HitTestBehavior.opaque,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                  Icon(isActive ? tab.activeIcon : tab.icon,
                      color: isActive ? tab.activeColor : NativColors.creamDim, size: 22),
                  if ((tab.badge ?? 0) > 0)
                    Positioned(right: -10, top: -6,
                        child: Container(width: 16, height: 16,
                            decoration: const BoxDecoration(color: NativColors.gold, shape: BoxShape.circle),
                            child: Center(child: Text('${tab.badge}',
                                style: const TextStyle(fontSize: 9, color: NativColors.black, fontWeight: FontWeight.bold))))),
                ]),
                const SizedBox(height: 3),
                Text(tab.label, style: TextStyle(
                    fontSize: 10,
                    color: isActive ? tab.activeColor : NativColors.creamDim,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.normal)),
                const SizedBox(height: 3),
                // ✅ المؤشر السفلي يتغير لونه حسب القسم
                AnimatedContainer(duration: const Duration(milliseconds: 200),
                    width: isActive ? 14 : 0, height: 2,
                    decoration: BoxDecoration(color: tab.activeColor, borderRadius: BorderRadius.circular(1))),
              ]),
            ));
          })))),
    );
  }
}

// ✅ MainShell — للـ ShellRoute في go_router
class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      backgroundColor: NativColors.black,
      body: child,
      bottomNavigationBar: BottomNavBar(currentRoute: currentRoute, isAdmin: false),
    );
  }
}

class _Tab {
  final IconData icon, activeIcon;
  final String label, route;
  final int? badge;
  final Color activeColor; 
  const _Tab({
    required this.icon, 
    required this.activeIcon, 
    required this.label, 
    required this.route, 
    this.badge,
    required this.activeColor,
  });
}
