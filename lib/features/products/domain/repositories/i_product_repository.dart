// ============================================================
// lib/features/products/domain/repositories/i_product_repository.dart
// SOLID: Dependency Inversion — الـ domain بيعتمد على interface مش implementation
// ============================================================
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/product.dart';

abstract class IProductRepository {
  // Either = Left(Failure) | Right(Success) — no exceptions ✅
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProductById(String id);
  Future<Either<Failure, void>> addProduct(Product product);
  Future<Either<Failure, void>> updateProduct(Product product);
  Future<Either<Failure, void>> deleteProduct(String id);
  Stream<List<Product>> watchProducts(); // real-time stream
}