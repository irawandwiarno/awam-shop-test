import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:shop_awan/core/constants/app_constant.dart';
import 'package:shop_awan/core/constants/app_images.dart';
import 'package:shop_awan/helper/gap.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/product_skeleton.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts(refresh: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<ProductProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _deleteProduct(BuildContext context, int id, String title) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: _DeleteSheetContent(title, context, id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: _showSearch
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                onChanged: (v) => context.read<ProductProvider>().search(v),
              )
            : Container(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppImages.logoOrange,
                      height: 35.0,
                      width: 35.0,
                    ),
                    Gap.h(5),
                    Text(
                      "Shop",
                      style: TextStyle(
                          color: Colors.orange.shade600,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    )
                  ],
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            color: Colors.black87,
            onPressed: () {
              setState(() => _showSearch = !_showSearch);
              if (!_showSearch) {
                _searchCtrl.clear();
                context.read<ProductProvider>().clearSearch();
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.pushNamed(context, '/product-form');
        },
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          // Loading initial
          if (provider.listState == ViewState.loading) {
            return const ProductSkeletonGrid();
          }

          // Error
          if (provider.listState == ViewState.error) {
            return ErrorStateWidget(
              message: provider.errorMessage,
              onRetry: () => provider.fetchProducts(refresh: true),
            );
          }

          // Empty
          if (provider.listState == ViewState.empty) {
            return EmptyStateWidget(
              title: provider.isSearching
                  ? 'No results for "${provider.searchQuery}"'
                  : 'No products yet',
              subtitle: provider.isSearching
                  ? 'Try a different keyword.'
                  : 'Add your first product.',
              buttonLabel: provider.isSearching ? null : 'Add product',
              onAction: provider.isSearching
                  ? null
                  : () => Navigator.pushNamed(context, '/product-form'),
            );
          }

          return RefreshIndicator(
            color: const Color(0xFFFF6B35),
            onRefresh: () => provider.fetchProducts(refresh: true),
            child: MasonryGridView.count(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              itemCount: provider.products.length + (provider.hasMore ? 2 : 0),
              itemBuilder: (context, index) {
                if (index >= provider.products.length) {
                  return const ProductSkeleton();
                }
                final product = provider.products[index];
                return ProductCard(
                  product: product,
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/product-detail',
                    arguments: product.id,
                  ),
                  onDelete: () =>
                      _deleteProduct(context, product.id, product.title),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _DeleteSheetContent(String title, BuildContext context, int id) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            )),
        Gap.v(20),
        const Icon(Icons.warning_amber_rounded, size: 48, color: Colors.orange),
        Gap.v(12),
        const Text('Delete product?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Gap.v(8),
        Text('"$title" will be permanently removed.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
        Gap.v(24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok =
                  await context.read<ProductProvider>().deleteProduct(id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok ? 'Product deleted' : 'Failed to delete'),
                  backgroundColor: ok ? Colors.green : Colors.red,
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Delete'),
          ),
        ),
        Gap.v(8),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
        ),
      ],
    );
  }
}
