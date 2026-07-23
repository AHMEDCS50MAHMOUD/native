// lib/features/auth/presentation/screens/login_screen.dart
// NATIV — Luxury Admin Login
import 'package:firebase_auth/firebase_auth.dart';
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

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading  = false;
  bool _obscure  = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // محاولة تسجيل الدخول
      await ref.read(firebaseAuthProvider).signInWithEmailAndPassword(
        email:    _emailCtrl.text.trim(),
        password: _passCtrl.text, // حذفنا الـ trim من هنا عشان لو فيه مسافات مقصودة
      );
      
      if (mounted) context.go(RouteNames.adminDashboard);
      
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message = 'بيانات الدخول غير صحيحة';
        if (e.code == 'user-not-found' || e.code == 'invalid-credential' || e.code == 'wrong-password') {
          message = 'الإيميل أو كلمة المرور غير صحيحة';
        } else if (e.code == 'network-request-failed') {
          message = 'خطأ في الاتصال بالإنترنت';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(message),
          backgroundColor: NativColors.error,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: NativColors.error,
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NATIV', style: TextStyle(color: NativColors.gold, fontSize: 32, fontWeight: FontWeight.w200, letterSpacing: 10)),
                  const SizedBox(height: 8),
                  const Text('لوحة التحكم', style: TextStyle(color: NativColors.creamMuted, fontSize: 14)),
                  const SizedBox(height: 40),
                  
                  const Text('البريد الإلكتروني', style: TextStyle(color: NativColors.creamDim, fontSize: 11)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailCtrl,
                    style: const TextStyle(color: NativColors.cream),
                    decoration: const InputDecoration(hintText: 'admin@nativ.com'),
                    validator: (v) => v == null || !v.contains('@') ? 'بريد غير صحيح' : null,
                  ),
                  const SizedBox(height: 20),
                  
                  const Text('كلمة المرور', style: TextStyle(color: NativColors.creamDim, fontSize: 11)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    style: const TextStyle(color: NativColors.cream),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: NativColors.creamDim, size: 18),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.length < 6 ? 'كلمة المرور قصيرة' : null,
                  ),
                  const SizedBox(height: 40),
                  
                  GestureDetector(
                    onTap: _loading ? null : _login,
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(color: _loading ? NativColors.goldDark : NativColors.gold, borderRadius: BorderRadius.circular(10)),
                      child: Center(
                        child: _loading 
                          ? const CircularProgressIndicator(color: NativColors.black, strokeWidth: 2)
                          : const Text('دخول', style: TextStyle(color: NativColors.black, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Center(child: TextButton(onPressed: () => context.go(RouteNames.home), child: const Text('العودة للمتجر', style: TextStyle(color: NativColors.creamDim)))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
