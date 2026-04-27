// ============================================================
// lib/features/products/data/datasources/firebase_product_ds.dart
// ============================================================
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/failures.dart';
import '../models/product_model.dart';

abstract class IProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
  Future<void> addProduct(ProductModel product);
  Future<void> updateProduct(ProductModel product);
  Future<void> deleteProduct(String id);
  Stream<List<ProductModel>> watchProducts();
}

class FirebaseProductDataSource implements IProductRemoteDataSource {
  final FirebaseFirestore _firestore;
  static const _collection = 'products';

  const FirebaseProductDataSource(this._firestore);

  CollectionReference get _ref => _firestore.collection(_collection);

  @override
  Future<List<ProductModel>> getProducts() async {
    final snap = await _ref
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    final doc = await _ref.doc(id).get();
    if (!doc.exists) throw const NotFoundFailure();
    return ProductModel.fromFirestore(doc);
  }

  @override
  Future<void> addProduct(ProductModel product) =>
      _ref.add(product.toFirestore());

  @override
  Future<void> updateProduct(ProductModel product) =>
      _ref.doc(product.id).update(product.toFirestore());

  @override
  Future<void> deleteProduct(String id) => _ref.doc(id).delete();

  @override
  Stream<List<ProductModel>> watchProducts() => _ref
      .where('isAvailable', isEqualTo: true)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => ProductModel.fromFirestore(d)).toList());
}
 