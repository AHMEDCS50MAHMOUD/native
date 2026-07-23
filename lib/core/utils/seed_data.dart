// lib/core/utils/seed_data.dart
// ✅ Fix: addProductProvider بدل addProductUseCaseProvider
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../di/providers.dart';
import '../../features/products/domain/entities/product.dart';

class SeedData {
  SeedData._();

  static final List<Map<String, dynamic>> sampleProducts = [
    {
      'name':          'تيشيرت قطن كلاسيك',
      'description':   'تيشيرت قطن 100% مريح للاستخدام اليومي',
      'price':         250.0,
      'category':      'تيشيرتات',
      'imageUrl':      'https://images.unsplash.com/photo-1581655353564-df123a1eb820?q=80&w=1000',
      'stockQuantity': 100,
    },
    {
      'name':          'Casual Style Sweatshirt',
      'description':   'سويت شيرت كاجوال مناسب للخروجات',
      'price':         600.0,
      'category':      'Sweatshirts',
      'imageUrl':      'https://images.unsplash.com/photo-1578587018452-892bacefd3f2?q=80&w=1000',
      'stockQuantity': 30,
    },
  ];

  // ✅ Fix: addProductProvider بدل addProductUseCaseProvider
  static Future<void> addSampleProducts(WidgetRef ref) async {
    final addProduct = ref.read(addProductProvider);
    for (final product in sampleProducts) {
      await addProduct.call(product);
    }
  }
}