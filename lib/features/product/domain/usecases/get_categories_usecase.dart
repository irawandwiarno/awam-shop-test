import '../repositories/product_repository.dart';

class GetCategoriesUsecase {
  final ProductRepository repository;
  GetCategoriesUsecase(this.repository);
  Future<List<String>> call() => repository.getCategories();
}