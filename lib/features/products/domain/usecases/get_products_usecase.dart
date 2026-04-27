// ============================================================
// lib/features/products/domain/usecases/get_products_usecase.dart
// SOLID: Single Responsibility — use case واحد بيعمل حاجة واحدة بس
// ============================================================
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class GetProductsUseCase {
  final IProductRepository _repository;

  // Constructor Injection — Dependency Inversion ✅
  const GetProductsUseCase(this._repository);

  Future<Either<Failure, List<Product>>> call() => _repository.getProducts();
}
