import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_awan/features/product/domain/usecases/get_categories_usecase.dart';
import 'core/network/http_client.dart';
import 'features/product/data/datasources/product_remote_datasource.dart';
import 'features/product/data/repositories/product_repo_impl.dart';
import 'features/product/domain/usecases/get_products_usecase.dart';
import 'features/product/domain/usecases/search_products_usecase.dart';
import 'features/product/domain/usecases/get_product_detail_usecase.dart';
import 'features/product/domain/usecases/create_product_usecase.dart';
import 'features/product/domain/usecases/update_product_usecase.dart';
import 'features/product/domain/usecases/delete_product_usecase.dart';
import 'features/product/presentation/providers/product_provider.dart';
import 'features/product/presentation/pages/splash_page.dart';
import 'features/product/presentation/pages/product_list_page.dart';
import 'features/product/presentation/pages/product_detail_page.dart';
import 'features/product/presentation/pages/product_form_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final httpClient = HttpClient();
    final datasource = ProductRemoteDatasourceImpl(httpClient: httpClient);
    final repository = ProductRepositoryImpl(datasource: datasource);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(
            getProducts: GetProductsUsecase(repository),
            searchProducts: SearchProductsUsecase(repository),
            getDetail: GetProductDetailUsecase(repository),
            createProduct: CreateProductUsecase(repository),
            updateProduct: UpdateProductUsecase(repository),
            deleteProduct: DeleteProductUsecase(repository),
            getCategories: GetCategoriesUsecase(repository),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'ShopCatalog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Roboto',
          colorSchemeSeed: const Color(0xFFFF6B35),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8F8F8),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashPage(),
          '/products': (_) => const ProductListPage(),
          '/product-detail': (_) => const ProductDetailPage(),
          '/product-form': (_) => const ProductFormPage(),
        },
      ),
    );
  }
}
