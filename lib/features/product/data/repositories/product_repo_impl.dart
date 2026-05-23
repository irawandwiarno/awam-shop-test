import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource datasource;
  ProductRepositoryImpl({required this.datasource});

  @override
  Future<List<Product>> getProducts({required int skip, required int limit}) =>
      datasource.getProducts(skip: skip, limit: limit);

  @override
  Future<List<Product>> searchProducts({required String query, required int skip, required int limit}) =>
      datasource.searchProducts(query: query, skip: skip, limit: limit);

  @override
  Future<Product> getProductDetail(int id) => datasource.getProductDetail(id);

  @override
  Future<Product> createProduct(Product product) =>
      datasource.createProduct(product as ProductModel);

  @override
  Future<Product> updateProduct(Product product) =>
      datasource.updateProduct(product as ProductModel);

  @override
  Future<bool> deleteProduct(int id) => datasource.deleteProduct(id);

  @override
  Future<List<String>> getCategories() => datasource.getCategories();
}
