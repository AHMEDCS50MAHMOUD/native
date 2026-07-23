
// ============================================================
// lib/core/network/api_providers.dart
// Riverpod providers للـ API data sources
// ============================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/orders/data/datasources/api_order_ds.dart';
import '../../features/products/data/datasources/api_product_ds.dart';
import '../../features/products/domain/entities/product.dart';
import 'api_client.dart';

final apiProductDsProvider = Provider<ApiProductDataSource>(
      (ref) => ApiProductDataSource(ref.watch(dioProvider)),
);

final apiOrderDsProvider = Provider<ApiOrderDataSource>(
      (ref) => ApiOrderDataSource(ref.watch(dioProvider)),
);

// Products من الـ API (مع search و category)
final apiProductsProvider = FutureProvider.family<List<Product>, Map<String, String?>>(
      (ref, filters) async {
    final ds = ref.watch(apiProductDsProvider);
    return ds.getProducts(
      category:  filters['category'],
      search:    filters['search'],
      available: filters['available'] == 'true' ? true : null,
    );
  },
);

// Categories من الـ API
final apiCategoriesProvider = FutureProvider<List<String>>(
      (ref) => ref.watch(apiProductDsProvider).getCategories(),
);

// Order Stats للأدمن
final orderStatsProvider = FutureProvider<Map<String, dynamic>>(
      (ref) => ref.watch(apiOrderDsProvider).getOrderStats(),
);