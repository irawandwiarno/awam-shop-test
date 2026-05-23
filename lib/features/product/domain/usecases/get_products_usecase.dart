import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductsUsecase {
  final ProductRepository repository;
  GetProductsUsecase(this.repository);
  Future<List<Product>> call({required int skip, required int limit}) =>
      repository.getProducts(skip: skip, limit: limit);
}
