// lib/features/auth/presentation/screens/customer_login_screen.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';

class CustomerLoginScreen extends ConsumerStatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  ConsumerState<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends ConsumerState<CustomerLoginScreen> {
  bool _loading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _loading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await ref.read(firebaseAuthProvider).signInWithCredential(credential);
      
      if (mounted) {
        context.go(RouteNames.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تسجيل الدخول: $e'), backgroundColor: NativColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NativColors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('NATIV',
                  style: TextStyle(color: NativColors.gold, fontSize: 40,
                      fontWeight: FontWeight.w200, letterSpacing: 12)),
              const SizedBox(height: 10),
              const Text('Luxury Fashion Store',
                  style: TextStyle(color: NativColors.creamDim, fontSize: 14, letterSpacing: 4)),
              const SizedBox(height: 60),
              
              if (_loading)
                const CircularProgressIndicator(color: NativColors.gold)
              else
                ElevatedButton.icon(
                  onPressed: _signInWithGoogle,
                  icon: Image.network('https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg', height: 20, width: 20,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.login, color: Colors.white),),
                  label: const Text('تسجيل الدخول بجوجل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => context.go(RouteNames.home),
                child: const Text('تخطي والدخول كزائر', style: TextStyle(color: NativColors.creamDim)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
