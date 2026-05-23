import '../entities/product.dart';
import '../repositories/product_repository.dart';

class UpdateProductUsecase {
  final ProductRepository repository;
  UpdateProductUsecase(this.repository);
  Future<Product> call(Product product) => repository.updateProduct(product);
}
