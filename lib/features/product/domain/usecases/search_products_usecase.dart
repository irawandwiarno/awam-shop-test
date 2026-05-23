import '../entities/product.dart';
import '../repositories/product_repository.dart';

class SearchProductsUsecase {
  final ProductRepository repository;
  SearchProductsUsecase(this.repository);
  Future<List<Product>> call({required String query, required int skip, required int limit}) =>
      repository.searchProducts(query: query, skip: skip, limit: limit);
}
