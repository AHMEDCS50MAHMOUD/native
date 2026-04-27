import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nativ/services/product_service.dart';
import 'package:nativ/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        Provider<ProductService>(create: (_) => ProductService()),
      ],
      child: const NativApp(),
    ),
  );
}

class NativApp extends StatelessWidget {
  const NativApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nativ Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
