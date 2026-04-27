// ============================================================
// lib/core/di/providers.dart
// Dependency Injection بـ Riverpod — كل الـ providers هنا
// ============================================================
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/products/data/datasources/firebase_product_ds.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/entities/cart_item.dart';
import '../../features/products/domain/entities/product.dart';
import '../../features/products/domain/repositories/i_product_repository.dart';
import '../../features/products/domain/usecases/add_product_usecase.dart';
import '../../features/products/domain/usecases/delete_product_usecase.dart';
import '../../features/products/domain/usecases/get_products_usecase.dart';
import '../../features/products/domain/usecases/place_order_usecase.dart';
import '../../features/products/domain/usecases/update_product_usecase.dart';

import '../constants/whatsapp_config.dart';
import '../services/whatsapp_service.dart';


// ─── Infrastructure ──────────────────────────────────────────
final firestoreProvider = Provider<FirebaseFirestore>(
      (_) => FirebaseFirestore.instance,
);

final firebaseAuthProvider = Provider<FirebaseAuth>(
      (_) => FirebaseAuth.instance,
);

// ─── Services ────────────────────────────────────────────────
final whatsAppServiceProvider = Provider<IWhatsAppService>(
      (_) => const WhatsAppUrlService(
    phoneNumber: WhatsAppConfig.businessPhone,
  ),
);

// ─── Data Sources ────────────────────────────────────────────
final productRemoteDsProvider = Provider<IProductRemoteDataSource>(
      (ref) => FirebaseProductDataSource(ref.watch(firestoreProvider)),
);

// ─── Repositories ─────────────────────────────────────────────
final productRepositoryProvider = Provider<IProductRepository>(
      (ref) => ProductRepositoryImpl(ref.watch(productRemoteDsProvider)),
);

// ─── Use Cases ────────────────────────────────────────────────
final getProductsUseCaseProvider = Provider<GetProductsUseCase>(
      (ref) => GetProductsUseCase(ref.watch(productRepositoryProvider)),
);

final addProductUseCaseProvider = Provider<AddProductUseCase>(
      (ref) => AddProductUseCase(ref.watch(productRepositoryProvider)),
);

final updateProductUseCaseProvider = Provider<UpdateProductUseCase>(
      (ref) => UpdateProductUseCase(ref.watch(productRepositoryProvider)),
);

final deleteProductUseCaseProvider = Provider<DeleteProductUseCase>(
      (ref) => DeleteProductUseCase(ref.watch(productRepositoryProvider)),
);

final placeOrderUseCaseProvider = Provider<PlaceOrderUseCase>(
      (ref) => PlaceOrderUseCase(ref.watch(whatsAppServiceProvider)),
);

// ─── Feature Providers ───────────────────────────────────────

// Products stream (real-time)
final productsStreamProvider = StreamProvider<List<Product>>(
      (ref) => ref.watch(productRepositoryProvider).watchProducts(),
);

// Cart state
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
      (ref) => CartNotifier(),
);

// Admin auth state
final adminAuthProvider = StreamProvider<User?>(
      (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

// ─── Cart Notifier ────────────────────────────────────────────
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(Product product) {
    final index = state.indexWhere((e) => e.product.id == product.id);
    if (index >= 0) {
      // المنتج موجود — زوّد الكمية
      final updated = List<CartItem>.from(state);
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
      state = updated;
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  void removeItem(String productId) {
    state = state.where((e) => e.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = state
        .map((e) => e.product.id == productId ? e.copyWith(quantity: quantity) : e)
        .toList();
  }

  void clearCart() => state = [];

  double get total =>
      state.fold(0, (sum, item) => sum + item.totalPrice);

  int get itemCount => state.fold(0, (sum, item) => sum + item.quantity);
}
