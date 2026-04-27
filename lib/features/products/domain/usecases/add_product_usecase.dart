import 'package:dartz/dartz.dart';
import 'package:nativ/features/products/domain/entities/product.dart';
import 'package:nativ/features/products/domain/repositories/i_product_repository.dart';

import '../../../../core/error/failures.dart';

class AddProductUseCase {
  final IProductRepository _repository;
  const AddProductUseCase(this._repository);

  Future<Either<Failure, void>> call(Product product) =>
      _repository.addProduct(product);
}