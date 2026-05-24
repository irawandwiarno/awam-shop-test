import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop_awan/features/product/presentation/widgets/product_detail_skeleton.dart';
import 'package:shop_awan/helper/gap.dart';
import '../providers/product_provider.dart';
import '../widgets/error_state_widget.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = ModalRoute.of(context)!.settings.arguments as int;
      context.read<ProductProvider>().fetchDetail(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          if (provider.detailState == ViewState.loading) {
            return const Center(
              child: const ProductDetailSkeleton(),
            );
          }

          if (provider.detailState == ViewState.error) {
            return ErrorStateWidget(
              message: provider.errorMessage,
              onRetry: () {
                final id = ModalRoute.of(context)!.settings.arguments as int;
                provider.fetchDetail(id);
              },
            );
          }

          final product = provider.selectedProduct;
          if (product == null) return const SizedBox();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: Colors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  color: Colors.black87,
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined),
                    color: Colors.orange.shade500,
                    onPressed: () {
                      Share.share(
                        '${product.title}\n\nPrice: \$${product.price}\n\n${product.description}',
                        subject: product.title,
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    color: Colors.orange.shade500,
                    onPressed: () => Navigator.pushNamed(
                      context,
                      '/product-form',
                      arguments: product,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: product.thumbnail.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: product.thumbnail,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: Colors.grey.shade100),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.broken_image),
                        )
                      : Image.file(
                          File(product.thumbnail),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B35).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFFF6B35),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Gap.v(12),
                      Text(product.title,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      Gap.v(8),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFA726), size: 18),
                          const SizedBox(width: 4),
                          Text('${product.rating.toStringAsFixed(1)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Text('· ${product.brand}',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      Gap.v(5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6B35),
                            ),
                          ),
                          Gap.h(5),
                          _discound(
                              price: product.price,
                              discountPercentage: product.discountPercentage),
                        ],
                      ),

                      const Divider(height: 32),
                      const Text('Description',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Gap.v(8),
                      Text(product.description,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              height: 1.6)),
                      const Divider(height: 32),
                      const Text('Specifications',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Gap.v(12),
                      _specRow('Brand', product.brand),
                      _specRow('Category', product.category),
                      _specRow('Stock', '${product.stock} units'),
                      _specRow('Rating', '${product.rating}/5'),
                      Gap.v(80),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _specRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _discound({required price, required discountPercentage}) {
    if (discountPercentage < 1) return Gap.all(0);
    return Text(
      '\$${(price / (1 - (discountPercentage / 100))).toStringAsFixed(2)}',
      style: const TextStyle(
        fontSize: 17,
        color: Colors.grey,
        decoration: TextDecoration.lineThrough,
      ),
    );
  }
}
