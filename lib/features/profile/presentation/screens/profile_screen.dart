// lib/features/profile/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(adminAuthProvider).valueOrNull;
    final isLoggedIn = user != null;

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: const Text('حسابي',
            style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        // ── Avatar ────────────────────────────────────────────
        Center(child: Column(children: [
          Container(width: 80, height: 80,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: NativColors.gold.withOpacity(0.4), width: 0.5),
                  color: NativColors.blackCard),
              child: isLoggedIn && user.photoURL != null 
                  ? ClipOval(child: Image.network(user.photoURL!))
                  : const Icon(Icons.person_outline, size: 36, color: NativColors.creamDim)),
          const SizedBox(height: 12),
          Text(isLoggedIn ? (user.displayName ?? user.email?.split('@').first ?? 'مرحباً بك') : 'أهلاً بك في NATIV',
              style: const TextStyle(color: NativColors.cream, fontSize: 16, fontWeight: FontWeight.w300, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(isLoggedIn ? (user.email ?? '') : 'تسوق بكل سهولة ويسر',
              style: const TextStyle(color: NativColors.creamDim, fontSize: 12)),
          
          if (!isLoggedIn) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.push(RouteNames.login),
              style: ElevatedButton.styleFrom(backgroundColor: NativColors.gold, foregroundColor: Colors.black),
              child: const Text('تسجيل الدخول'),
            ),
          ]
        ])),

        Container(margin: const EdgeInsets.symmetric(vertical: 28), height: 0.5, color: NativColors.blackBorder),

        // ── Menu Items ────────────────────────────────────────
        const _SectionTitle(title: 'طلباتي'),
        const SizedBox(height: 10),
        _MenuItem(icon: Icons.receipt_long_outlined, title: 'سجل الطلبات', subtitle: 'عرض جميع طلباتك السابقة',
            onTap: () => context.push('/orders-history')),

        const SizedBox(height: 20),
        const _SectionTitle(title: 'المتجر'),
        const SizedBox(height: 10),
        _MenuItem(icon: Icons.storefront_outlined, title: 'تصفح المنتجات', subtitle: 'اكتشف أحدث الموضة',
            onTap: () => context.go(RouteNames.home)),

        const SizedBox(height: 20),
        const _SectionTitle(title: 'الإعدادات'),
        const SizedBox(height: 10),
        _MenuItem(icon: Icons.info_outline, title: 'عن التطبيق', subtitle: 'NATIV App v1.0.0',
            onTap: () => _showAbout(context)),
            
        if (isLoggedIn) ...[
          const SizedBox(height: 20),
          const _SectionTitle(title: 'الحساب'),
          const SizedBox(height: 10),
          _MenuItem(
            icon: Icons.logout, 
            title: 'تسجيل الخروج', 
            subtitle: 'الخروج من حسابك الحالي', 
            onTap: () async {
              await ref.read(firebaseAuthProvider).signOut();
              if (context.mounted) context.go(RouteNames.home);
            },
          ),
        ],
      ]),
    );
  }

  void _showAbout(BuildContext context) => showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF3EAFB),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NATIV App',
              style: TextStyle(color: Color(0xFF1D1B20), fontSize: 32, fontWeight: FontWeight.w400),
            ),
            const Text(
              '1.0.0',
              style: TextStyle(color: Color(0xFF49454F), fontSize: 16),
            ),
            const SizedBox(height: 24),
            const Text(
              'Copyright © 2026',
              style: TextStyle(color: Color(0xFF49454F), fontSize: 14),
            ),
            const SizedBox(height: 32),
            const Text(
              'Developer: Ahmed Darwish',
              style: TextStyle(color: Color(0xFF1D1B20), fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Text(
              'Email:',
              style: TextStyle(color: Color(0xFF1D1B20), fontSize: 16),
            ),
            const Text(
              'ahmed.mahmoud.40rhh@gmail.com',
              style: TextStyle(color: Color(0xFF49454F), fontSize: 16),
            ),
            const Text(
              'Phone: +201143621765',
              style: TextStyle(color: Color(0xFF1D1B20), fontSize: 16),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close', style: TextStyle(color: Color(0xFF6750A4), fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) => Text(title.toUpperCase(),
      style: const TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 3));
}

class _MenuItem extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: NativColors.blackCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NativColors.blackBorder, width: 0.5)),
        child: Row(children: [
          Container(width: 38, height: 38,
              decoration: BoxDecoration(color: NativColors.blackSoft, shape: BoxShape.circle),
              child: Icon(icon, color: NativColors.creamMuted, size: 18)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: NativColors.cream, fontSize: 13, fontWeight: FontWeight.w500)),
            Text(subtitle, style: const TextStyle(color: NativColors.creamDim, fontSize: 11)),
          ])),
          const Icon(Icons.arrow_forward_ios, size: 12, color: NativColors.creamDim),
        ])),
  );
}
