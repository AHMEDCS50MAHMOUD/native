

// ============================================================
// lib/features/orders/data/datasources/api_order_ds.dart
// ============================================================
import 'package:dio/dio.dart';

class ApiOrderDataSource {
  final Dio _dio;
  const ApiOrderDataSource(this._dio);

  // POST /api/orders — بيبعت الأوردر ويرجع whatsappMessage
  Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String customerPhone,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    String? notes,
  }) async {
    final response = await _dio.post('/orders', data: {
      'customerName':  customerName,
      'customerPhone': customerPhone,
      'items':         items,
      'totalAmount':   totalAmount,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return response.data as Map<String, dynamic>;
  }

  // GET /api/orders [Admin]
  Future<List<Map<String, dynamic>>> getOrders({
    String? status,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get(
      '/orders',
      queryParameters: {
        if (status != null) 'status': status,
        'page':  page,
        'limit': limit,
      },
      options: Options(extra: {'requiresAuth': true}),
    );
    return List<Map<String, dynamic>>.from(response.data['data'] as List);
  }

  // GET /api/orders/stats [Admin]
  Future<Map<String, dynamic>> getOrderStats() async {
    final response = await _dio.get(
      '/orders/stats',
      options: Options(extra: {'requiresAuth': true}),
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  // PATCH /api/orders/:id/status [Admin]
  Future<void> updateOrderStatus(String id, String status) async {
    await _dio.patch(
      '/orders/$id/status',
      data: {'status': status},
      options: Options(extra: {'requiresAuth': true}),
    );
  }
}