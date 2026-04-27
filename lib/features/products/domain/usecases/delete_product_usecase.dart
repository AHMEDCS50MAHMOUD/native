
// ============================================================
// lib/features/products/domain/usecases/delete_product_usecase.dart
// ============================================================
import 'package:dartz/dartz.dart' show Either;
import 'package:nativ/core/error/failures.dart';
import 'package:nativ/features/products/domain/repositories/i_product_repository.dart';

class DeleteProductUseCase {
  final IProductRepository _repository;
  const DeleteProductUseCase(this._repository);

  Future<Either<Failure, void>> call(String id) =>
      _repository.deleteProduct(id);
}