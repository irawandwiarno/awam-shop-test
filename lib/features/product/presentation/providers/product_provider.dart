import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shop_awan/features/product/domain/usecases/get_categories_usecase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import '../../domain/usecases/get_product_detail_usecase.dart';
import '../../domain/usecases/create_product_usecase.dart';
import '../../domain/usecases/update_product_usecase.dart';
import '../../domain/usecases/delete_product_usecase.dart';

enum ViewState { idle, loading, success, error, empty }

class ProductProvider extends ChangeNotifier {
  final GetProductsUsecase _getProducts;
  final SearchProductsUsecase _searchProducts;
  final GetProductDetailUsecase _getDetail;
  final CreateProductUsecase _createProduct;
  final UpdateProductUsecase _updateProduct;
  final DeleteProductUsecase _deleteProduct;
  final GetCategoriesUsecase _getCategoriesUsecase;

  ProductProvider({
    required GetProductsUsecase getProducts,
    required SearchProductsUsecase searchProducts,
    required GetProductDetailUsecase getDetail,
    required CreateProductUsecase createProduct,
    required UpdateProductUsecase updateProduct,
    required DeleteProductUsecase deleteProduct,
    required GetCategoriesUsecase getCategories,
  })  : _getProducts = getProducts,
        _searchProducts = searchProducts,
        _getDetail = getDetail,
        _createProduct = createProduct,
        _updateProduct = updateProduct,
        _deleteProduct = deleteProduct,
        _getCategoriesUsecase = getCategories;

  // --- List state ---
  ViewState _listState = ViewState.idle;
  ViewState get listState => _listState;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<String> _categories = [];
  List<String> get categories => _categories;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  int _skip = 0;
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  // --- Search state ---
  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;

  // --- Detail state ---
  ViewState _detailState = ViewState.idle;
  ViewState get detailState => _detailState;
  Product? _selectedProduct;
  Product? get selectedProduct => _selectedProduct;

  // --- Form state ---
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  // ── Fetch list ──────────────────────────────────────────────────────────────
  Future<void> fetchProducts({bool refresh = false}) async {
    if (refresh) {
      _skip = 0;
      _hasMore = true;
      _products = [];
      _searchQuery = '';
    }

    if (_listState == ViewState.loading) return;

    _listState = _products.isEmpty ? ViewState.loading : ViewState.success;
    notifyListeners();

    try {
      final result = await _getProducts(
        skip: _skip,
        limit: ApiConstants.pageSize,
      );
      _skip += result.length;
      _hasMore = result.length == ApiConstants.pageSize;
      _products = [..._products, ...result];
      _listState = _products.isEmpty ? ViewState.empty : ViewState.success;
    } on Failure catch (f) {
      _errorMessage = f.message;
      if (_products.isEmpty) _listState = ViewState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong.';
      if (_products.isEmpty) _listState = ViewState.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      List<Product> result;
      if (isSearching) {
        result = await _searchProducts(
            query: _searchQuery, skip: _skip, limit: ApiConstants.pageSize);
      } else {
        result = await _getProducts(skip: _skip, limit: ApiConstants.pageSize);
      }
      _skip += result.length;
      _hasMore = result.length == ApiConstants.pageSize;
      _products = [..._products, ...result];
    } catch (_) {}

    _isLoadingMore = false;
    notifyListeners();
  }

  // ── Search ──────────────────────────────────────────────────────────────────
  Future<void> search(String query) async {
    _searchQuery = query.trim();
    _skip = 0;
    _hasMore = true;
    _products = [];
    _listState = ViewState.loading;
    notifyListeners();

    try {
      final result = _searchQuery.isEmpty
          ? await _getProducts(skip: 0, limit: ApiConstants.pageSize)
          : await _searchProducts(
              query: _searchQuery, skip: 0, limit: ApiConstants.pageSize);
      _skip = result.length;
      _hasMore = result.length == ApiConstants.pageSize;
      _products = result;
      _listState = result.isEmpty ? ViewState.empty : ViewState.success;
    } on Failure catch (f) {
      _errorMessage = f.message;
      _listState = ViewState.error;
    }
    notifyListeners();
  }

  void clearSearch() => search('');

  // ── Detail ──────────────────────────────────────────────────────────────────
  Future<void> fetchDetail(int id) async {
    _detailState = ViewState.loading;
    _selectedProduct = null;
    notifyListeners();

    try {
      _selectedProduct = await _getDetail(id);
      _detailState = ViewState.success;
    } on Failure catch (_) {
      final local = _products.where((p) => p.id == id).firstOrNull;
      if (local != null) {
        _selectedProduct = local;
        _detailState = ViewState.success;
      } else {
        _errorMessage = 'Product not found';
        _detailState = ViewState.error;
      }
    }
    notifyListeners();
  }

  // ── CRUD ────────────────────────────────────────────────────────────────────
  Future<bool> createProduct(Product product) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final created = await _createProduct(product);
      _products = [created, ..._products];
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final updated = await _updateProduct(product);
      final idx = _products.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        _products = List.from(_products)..[idx] = updated;
      }
      if (_selectedProduct?.id == updated.id) _selectedProduct = updated;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on Failure catch (f) {
      _errorMessage = f.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _deleteProduct(id);
    } on Failure catch (_) {
      final exists = _products.any((p) => p.id == id);
      if (!exists) {
        _errorMessage = 'Product not found';
        notifyListeners();
        return false;
      }
    }

    // Hapus file gambar lokal jika ada
    final product = _products.firstWhere((p) => p.id == id);
    final thumbnail = product.thumbnail;
    if (!thumbnail.startsWith('http')) {
      final file = File(thumbnail);
      if (await file.exists()) await file.delete();
    }

    _products = _products.where((p) => p.id != id).toList();
    if (_products.isEmpty) _listState = ViewState.empty;

    notifyListeners();
    return true;
  }

  Future<void> fetchCategories() async {
    final res = await _getCategoriesUsecase();
    _categories = res;
    notifyListeners();
  }
}
