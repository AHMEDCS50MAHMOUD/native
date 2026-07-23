// ============================================================
// lib/features/splash/presentation/screens/onboarding_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router_final.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _current = 0;

  static final _pages = [
    const _OnboardPage(
      icon: Icons.checkroom_outlined,
      title: 'أحدث الموضة',
      body: 'اكتشف أحدث صيحات الموضة\nبأسعار تناسب الجميع',
      color: Color(0xFF6C3EBC),
    ),
    const _OnboardPage(
      icon: Icons.shopping_bag_outlined,
      title: 'تسوق بسهولة',
      body: 'أضف منتجاتك للسلة\nوأكد طلبك في ثوانٍ',
      color: Color(0xFF1D9E75),
    ),
    const _OnboardPage(
      icon: Icons.chat,
      title: 'دفع سهل عبر واتساب',
      body: 'أرسل طلبك مباشرة عبر واتساب\nونتواصل معك فوراً',
      color: Color(0xFF25D366),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _pages[i],
          ),

          // Skip button
          Positioned(
            top: 52,
            left: 20,
            child: TextButton(
              onPressed: () => context.go(RouteNames.home),
              child: const Text('تخطي',
                  style: TextStyle(color: Colors.grey)),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                        (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _current == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _current == i
                            ? _pages[_current].color
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Next / Start button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: FilledButton(
                    onPressed: () {
                      if (_current < _pages.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        context.go(RouteNames.home);
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: _pages[_current].color,
                    ),
                    child: Text(
                      _current < _pages.length - 1 ? 'التالي' : 'ابدأ التسوق',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _OnboardPage(
      {required this.icon,
        required this.title,
        required this.body,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           Container(
             width: 140,
             height: 140,
             decoration: BoxDecoration(
               color: color.withValues(alpha: 0.1),
               shape: BoxShape.circle,
             ),
            child: Icon(icon, size: 70, color: color),
          ),
          const SizedBox(height: 40),
          Text(title,
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color)),
          const SizedBox(height: 16),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 15, height: 1.7, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
