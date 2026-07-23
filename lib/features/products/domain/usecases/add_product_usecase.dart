import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/product.dart';
import '../repositories/i_product_repository.dart';

class AddProductUseCase {
  final IProductRepository _repository;
  const AddProductUseCase(this._repository);

  Future<Either<Failure, void>> call(Product product) =>
      _repository.addProduct(product);
}