
// lib/features/products/data/models/product_model_api.dart
// ============================================================
// إضافة fromApi factory للـ ProductModel عشان يتعامل مع الـ API response
// ============================================================
import 'package:clothing_store/features/products/data/models/product_model.dart';

import '../../domain/entities/product.dart';

extension ProductModelApi on ProductModel {
  // Factory من الـ API response (JSON من Node.js)
  static Product fromApi(Map<String, dynamic> json) {
    return Product(
      id:            json['id']?.toString() ?? '',
      name:          json['name'] ?? '',
      description:   json['description'] ?? '',
      price:         (json['price'] as num).toDouble(),
      category:      json['category'] ?? '',
      imageUrl:      json['imageUrl'] ?? '',
      stockQuantity: json['stockQuantity'] ?? 0,
      isAvailable:   json['isAvailable'] ?? true,
      createdAt:     json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
