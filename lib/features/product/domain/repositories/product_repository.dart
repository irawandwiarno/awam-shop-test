import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({required int skip, required int limit});
  Future<List<Product>> searchProducts({
    required String query,
    required int skip,
    required int limit,
  });
  Future<Product> getProductDetail(int id);
  Future<Product> createProduct(Product product);
  Future<Product> updateProduct(Product product);
  Future<bool> deleteProduct(int id);
  Future<List<String>> getCategories();
}
