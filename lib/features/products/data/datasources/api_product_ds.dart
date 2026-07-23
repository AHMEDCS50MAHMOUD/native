
// ============================================================
// lib/features/products/data/datasources/api_product_ds.dart
// Data Source يتكلم مع الـ API بدل Firebase مباشرة
// ============================================================
import 'package:dio/dio.dart';
import '../../domain/entities/product.dart';
import '../models/product_model.dart';

class ApiProductDataSource {
  final Dio _dio;
  const ApiProductDataSource(this._dio);

  // GET /api/products
  Future<List<Product>> getProducts({
    String? category,
    bool? available,
    String? search,
  }) async {
    final response = await _dio.get(
      '/products',
      queryParameters: {
        if (category != null) 'category': category,
        if (available != null) 'available': available.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    final List data = response.data['data'] as List;
    return data.map((e) => ProductModel.fromApi(e)).toList();
  }

  // GET /api/products/:id
  Future<Product> getProductById(String id) async {
    final response = await _dio.get('/products/$id');
    return ProductModel.fromApi(response.data['data']);
  }

  // GET /api/products/categories
  Future<List<String>> getCategories() async {
    final response = await _dio.get('/products/categories');
    return List<String>.from(response.data['data'] as List);
  }

  // POST /api/products [Admin]
  Future<Product> createProduct(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '/products',
      data: data,
      options: Options(extra: {'requiresAuth': true}),
    );
    return ProductModel.fromApi(response.data['data']);
  }

  // PUT /api/products/:id [Admin]
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _dio.put(
      '/products/$id',
      data: data,
      options: Options(extra: {'requiresAuth': true}),
    );
  }

  // DELETE /api/products/:id [Admin]
  Future<void> deleteProduct(String id) async {
    await _dio.delete(
      '/products/$id',
      options: Options(extra: {'requiresAuth': true}),
    );
  }
}