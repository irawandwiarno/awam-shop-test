import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/http_client.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDatasource {
  Future<List<ProductModel>> getProducts(
      {required int skip, required int limit});
  Future<List<ProductModel>> searchProducts(
      {required String query, required int skip, required int limit});
  Future<ProductModel> getProductDetail(int id);
  Future<ProductModel> createProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<bool> deleteProduct(int id);
  Future<List<String>> getCategories();
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final HttpClient httpClient;
  ProductRemoteDatasourceImpl({required this.httpClient});

  @override
  Future<List<ProductModel>> getProducts(
      {required int skip, required int limit}) async {
    final data = await httpClient.get(ApiConstants.products, queryParams: {
      'limit': limit.toString(),
      'skip': skip.toString(),
    });
    final products = data['products'] as List<dynamic>;
    return products
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ProductModel>> searchProducts(
      {required String query, required int skip, required int limit}) async {
    final data = await httpClient.get(ApiConstants.search, queryParams: {
      'q': query,
      'limit': limit.toString(),
      'skip': skip.toString(),
    });
    final products = data['products'] as List<dynamic>;
    return products
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductModel> getProductDetail(int id) async {
    final data = await httpClient.get('${ApiConstants.products}/$id');
    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> createProduct(ProductModel product) async {
    final data = await httpClient.post(
      '${ApiConstants.products}/add',
      body: product.toJson(),
    );
    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    final data = await httpClient.put(
      '${ApiConstants.products}/${product.id}',
      body: product.toJson(),
    );
    return ProductModel.fromJson(data);
  }

  @override
  Future<bool> deleteProduct(int id) async {
    final data = await httpClient.delete('${ApiConstants.products}/$id');
    return data['isDeleted'] as bool? ?? false;
  }

  @override
  Future<List<String>> getCategories() async {
    final res = await httpClient.getList(
      ApiConstants.categories,
    );

    return List<String>.from(res);
  }
}
