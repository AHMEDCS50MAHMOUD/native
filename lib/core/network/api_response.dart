// ============================================================
// lib/core/network/api_response.dart
// Wrapper موحد لكل الـ API responses
// ============================================================
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? count;

  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.count,
  });

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic)? fromData,
      ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'],
      count:   json['count'],
      data:    json['data'] != null && fromData != null
          ? fromData(json['data'])
          : null,
    );
  }
}