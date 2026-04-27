// ============================================================
// lib/features/products/domain/usecases/update_product_usecase.dart
// ============================================================
import 'package:dartz/dartz.dart';
import 'package:nativ/core/error/failures.dart';
import 'package:nativ/features/products/domain/entities/product.dart';
import 'package:nativ/features/products/domain/repositories/i_product_repository.dart' show IProductRepository;

class UpdateProductUseCase {
  final IProductRepository _repository;
  const UpdateProductUseCase(this._repository);

  Future<Either<Failure, void>> call(Product product) =>
      _repository.updateProduct(product);
}