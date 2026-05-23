import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetailUsecase {
  final ProductRepository repository;
  GetProductDetailUsecase(this.repository);
  Future<Product> call(int id) => repository.getProductDetail(id);
}
