// ============================================================
// lib/features/products/domain/usecases/update_product_usecase.dart
// ============================================================
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class UpdateProductUseCase {
  final IProductRepository _repository;
  const UpdateProductUseCase(this._repository);

  Future<Either<Failure, void>> call(Product product) =>
      _repository.updateProduct(product);
}