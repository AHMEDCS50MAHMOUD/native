// lib/features/auth/presentation/screens/login_screen.dart
// NATIV — Luxury Admin Login
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading  = false;
  bool _obscure  = true;

  late final AnimationController _animCtrl;
  late final Animation<double>   _fade;
  late final Animation<double>   _slide;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _slide = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(firebaseAuthProvider).signInWithEmailAndPassword(
        email:    _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      if (mounted) context.go(RouteNames.adminDashboard);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('بيانات الدخول غير صحيحة'),
          backgroundColor: NativColors.blackCard,
        ));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NativColors.black,
      body: AnimatedBuilder(
        animation: _animCtrl,
        builder: (_, __) => Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(0, _slide.value),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 60, 28, 28),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    // ── Header ────────────────────────────────
                    const Text('NATIV',
                        style: TextStyle(color: NativColors.gold, fontSize: 28,
                            fontWeight: FontWeight.w200, letterSpacing: 10)),
                    const SizedBox(height: 6),
                    const Text('لوحة التحكم',
                        style: TextStyle(color: NativColors.creamMuted, fontSize: 14, letterSpacing: 1)),

                    // Gold divider
                    Container(margin: const EdgeInsets.symmetric(vertical: 32),
                        height: 0.5, width: 48, color: NativColors.gold),

                    // ── Fields ────────────────────────────────
                    const Text('البريد الإلكتروني',
                        style: TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(color: NativColors.cream),
                      decoration: const InputDecoration(hintText: 'admin@nativ.com'),
                      validator: (v) => v == null || !v.contains('@') ? 'بريد غير صحيح' : null,
                    ),
                    const SizedBox(height: 20),
                    const Text('كلمة المرور',
                        style: TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      style: const TextStyle(color: NativColors.cream),
                      decoration: InputDecoration(
                        hintText: '••••••••',
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 18, color: NativColors.creamDim),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => v == null || v.length < 6 ? 'كلمة مرور قصيرة' : null,
                    ),

                    const SizedBox(height: 40),

                    // ── Login Button ──────────────────────────
                    GestureDetector(
                      onTap: _loading ? null : _login,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 52,
                        decoration: BoxDecoration(
                          color: _loading ? NativColors.goldDark : NativColors.gold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: _loading
                              ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: NativColors.black))
                              : const Text('دخول',
                              style: TextStyle(color: NativColors.black, fontSize: 15,
                                  fontWeight: FontWeight.w600, letterSpacing: 2)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 60),

                    // ── Footer ────────────────────────────────
                    Center(child: GestureDetector(
                      onTap: () => context.go(RouteNames.home),
                      child: const Text('← العودة للمتجر',
                          style: TextStyle(color: NativColors.creamDim, fontSize: 13, letterSpacing: 0.5)),
                    )),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}