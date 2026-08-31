// lib/core/di/providers.dart — النسخة النهائية الكاملة
// API + Firebase مع بعض
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../features/products/data/models/product_model.dart';
import '../../features/products/domain/entities/product.dart';
import '../network/api_client.dart';

// ════════════════════════════════════════════════════════════
// FIREBASE providers
// ════════════════════════════════════════════════════════════
final firestoreProvider =
Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);

final firebaseAuthProvider =
Provider<FirebaseAuth>((_) => FirebaseAuth.instance);

final googleSignInProvider = 
Provider<GoogleSignIn>((_) => GoogleSignIn());

final adminAuthProvider = StreamProvider<User?>(
      (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

// ════════════════════════════════════════════════════════════
// PRODUCTS — من الـ API
// ════════════════════════════════════════════════════════════

// gفلاتر البحث والكاتيجوري
final searchQueryProvider    = StateProvider<String>((_) => '');
final selectedCategoryProvider = StateProvider<String?>((_) => null);

// جيب كل المنتجات من الـ API
final productsApiProvider = FutureProvider<List<Product>>((ref) async {
  final dio      = ref.watch(dioProvider);
  final search   = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);

  final response = await dio.get(
    '/products',
    queryParameters: {
      if (search.isNotEmpty) 'search': search,
      if (category != null)  'category': category,
      'available': 'true',
    },
  );

  final List data = response.data['data'] as List;
  return data
      .map((e) => ProductModel.fromApi(e as Map<String, dynamic>))
      .toList();
});

// منتج واحد بالـ ID
final productByIdProvider =
FutureProvider.family<Product, String>((ref, id) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/products/$id');
  return ProductModel.fromApi(
      response.data['data'] as Map<String, dynamic>);
});

// الكاتيجوريات
final categoriesApiProvider = FutureProvider<List<String>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/products/categories');
  return List<String>.from(response.data['data'] as List);
});

// ════════════════════════════════════════════════════════════
// CART — في الـ Memory (StateNotifier)
// ════════════════════════════════════════════════════════════
final cartProvider =
StateNotifierProvider<CartNotifier, List<CartItem>>(
        (ref) => CartNotifier());

class CartItem {
  final Product product;
  final int quantity;
  const CartItem({required this.product, required this.quantity});

  double get totalPrice => product.price * quantity;

  CartItem copyWith({Product? product, int? quantity}) => CartItem(
    product:  product  ?? this.product,
    quantity: quantity ?? this.quantity,
  );
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(Product product) {
    final idx = state.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      final updated = List<CartItem>.from(state);
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + 1);
      state = updated;
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  void removeItem(String productId) =>
      state = state.where((e) => e.product.id != productId).toList();

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) { removeItem(productId); return; }
    state = state
        .map((e) => e.product.id == productId
        ? e.copyWith(quantity: quantity)
        : e)
        .toList();
  }

  void clearCart() => state = [];

  double get total =>
      state.fold(0, (sum, item) => sum + item.totalPrice);

  int get itemCount =>
      state.fold(0, (sum, item) => sum + item.quantity);
}

// ════════════════════════════════════════════════════════════
// ORDERS — بيبعت للـ API
// ════════════════════════════════════════════════════════════
final placeOrderProvider = Provider<PlaceOrderService>(
      (ref) => PlaceOrderService(ref.watch(dioProvider)),
);

class PlaceOrderService {
  final Dio _dio;
  const PlaceOrderService(this._dio);

  Future<Map<String, dynamic>> placeOrder({
    required String customerName,
    required String customerPhone,
    required List<CartItem> items,
    required double total,
    String? notes,
  }) async {
    final response = await _dio.post('/orders', data: {
      'customerName':  customerName,
      'customerPhone': customerPhone,
      'items': items.map((e) => {
        'productId': e.product.id,
        'name':      e.product.name,
        'qty':       e.quantity,
        'price':     e.product.price,
      }).toList(),
      'totalAmount': total,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return response.data as Map<String, dynamic>;
  }
}

// Admin orders
final ordersApiProvider = FutureProvider<List<Map<String, dynamic>>>(
      (ref) async {
    final dio = ref.watch(dioProvider);
    final response = await dio.get(
      '/orders',
      options: Options(extra: {'requiresAuth': true}),
    );
    return List<Map<String, dynamic>>.from(
        response.data['data'] as List);
  },
);

// ✅ Filter لفلترة الإيرادات
final statsPeriodProvider = StateProvider<String>((_) => 'monthly');

// Order stats
final orderStatsProvider =
FutureProvider<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final period = ref.watch(statsPeriodProvider);
  
  final response = await dio.get(
    '/orders/stats',
    queryParameters: {'period': period},
    options: Options(extra: {'requiresAuth': true}),
  );
  return response.data['data'] as Map<String, dynamic>;
});

// Admin: update order status
final updateOrderStatusProvider =
Provider<Future<void> Function(String id, String status)>(
      (ref) => (id, status) async {
    final dio = ref.read(dioProvider);
    await dio.patch(
      '/orders/$id/status',
      data: {'status': status},
      options: Options(extra: {'requiresAuth': true}),
    );
    // ✅ تحديث البيانات فوراً بعد التغيير
    ref.invalidate(ordersApiProvider);
    ref.invalidate(orderStatsProvider);
  },
);

// ════════════════════════════════════════════════════════════
// ADMIN PRODUCTS — CRUD عبر الـ API
// ════════════════════════════════════════════════════════════
final addProductProvider =
Provider<Future<void> Function(Map<String, dynamic>)>(
      (ref) => (data) async {
    final dio = ref.read(dioProvider);
    await dio.post(
      '/products',
      data: data,
      options: Options(extra: {'requiresAuth': true}),
    );
    ref.invalidate(productsApiProvider);
  },
);

final updateProductProvider =
Provider<Future<void> Function(String, Map<String, dynamic>)>(
      (ref) => (id, data) async {
    final dio = ref.read(dioProvider);
    await dio.put(
      '/products/$id',
      data: data,
      options: Options(extra: {'requiresAuth': true}),
    );
    ref.invalidate(productsApiProvider);
  },
);

final deleteProductProvider =
Provider<Future<void> Function(String)>(
      (ref) => (id) async {
    final dio = ref.read(dioProvider);
    await dio.delete(
      '/products/$id',
      options: Options(extra: {'requiresAuth': true}),
    );
    ref.invalidate(productsApiProvider);
  },
);