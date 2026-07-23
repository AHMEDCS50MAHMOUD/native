// lib/main.dart — NATIV Final
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router_final.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:          Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness:     Brightness.dark,
  ));

  // ✅ Fix: تحقق لو Firebase اتعمل initialize قبل كده
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // Notifications
  await NotificationService.instance.initialize();

  runApp(const ProviderScope(child: NativApp()));
}

class NativApp extends ConsumerWidget {
  const NativApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title:                     'NATIV',
      debugShowCheckedModeBanner: false,
      theme:                     AppTheme.darkTheme,
      routerConfig:              router,
    );
  }
}