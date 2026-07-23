// lib/features/splash/presentation/screens/splash_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_router_final.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _navigateTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.7, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();

    // Use a Timer so we can cancel it during tests / on dispose.
    _navigateTimer = Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final prefs = await _getPrefs();
      if (!mounted) return;
      if (prefs) {
        context.go(RouteNames.home);
      } else {
        context.go('/onboarding');
      }
    });
  }

  // بسيط: بنخزن locally لو الـ onboarding اتشافت
  Future<bool> _getPrefs() async {
    // لو مش عايز onboarding → خلّيها ترجع true دايماً
    return true;
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.primary,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Container(
                   width: 100,
                   height: 100,
                   decoration: BoxDecoration(
                     color: Colors.white.withValues(alpha: 0.15),
                     shape: BoxShape.circle,
                   ),
                  child: const Icon(Icons.storefront_outlined,
                      size: 54, color: Colors.white),
                ),
                const SizedBox(height: 20),
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                 Text(
                   'أفضل الملابس بأفضل الأسعار',
                   style: TextStyle(
                       fontSize: 14,
                       color: Colors.white.withValues(alpha: 0.8)),
                 ),
                const SizedBox(height: 60),
                 SizedBox(
                   width: 28,
                   height: 28,
                   child: CircularProgressIndicator(
                     strokeWidth: 2.5,
                     color: Colors.white.withValues(alpha: 0.6),
                   ),
                 ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
