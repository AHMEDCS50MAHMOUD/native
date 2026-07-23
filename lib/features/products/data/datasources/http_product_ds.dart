// lib/features/products/data/models/product_model.dart
// ✅ Fix: fromApi اتضافت كـ factory constructor مباشرة في ProductModel
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.category,
    required super.imageUrl,
    required super.stockQuantity,
    super.isAvailable,
    required super.createdAt,
  });

  // ✅ Fix: fromApi factory مباشرة هنا — مش في extension
  factory ProductModel.fromApi(Map<String, dynamic> json) {
    return ProductModel(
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

  // من Firestore
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id:            doc.id,
      name:          data['name'] ?? '',
      description:   data['description'] ?? '',
      price:         (data['price'] as num).toDouble(),
      category:      data['category'] ?? '',
      imageUrl:      data['imageUrl'] ?? '',
      stockQuantity: data['stockQuantity'] ?? 0,
      isAvailable:   data['isAvailable'] ?? true,
      createdAt:     (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // من Entity عادية
  factory ProductModel.fromEntity(Product product) => ProductModel(
    id:            product.id,
    name:          product.name,
    description:   product.description,
    price:         product.price,
    category:      product.category,
    imageUrl:      product.imageUrl,
    stockQuantity: product.stockQuantity,
    isAvailable:   product.isAvailable,
    createdAt:     product.createdAt,
  );

  Map<String, dynamic> toFirestore() => {
    'name':          name,
    'description':   description,
    'price':         price,
    'category':      category,
    'imageUrl':      imageUrl,
    'stockQuantity': stockQuantity,
    'isAvailable':   isAvailable,
    'createdAt':     Timestamp.fromDate(createdAt),
  };

  // ✅ Fix: toJson = toApi (عشان الكود القديم يشتغل)
  Map<String, dynamic> toJson() => toApi();

  // لـ API (بدون Timestamp)
  Map<String, dynamic> toApi() => {
    'name':          name,
    'description':   description,
    'price':         price,
    'category':      category,
    'imageUrl':      imageUrl,
    'stockQuantity': stockQuantity,
    'isAvailable':   isAvailable,
  };
}