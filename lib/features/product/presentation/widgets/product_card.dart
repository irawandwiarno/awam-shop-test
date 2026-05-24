import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shop_awan/helper/gap.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            _thumbnail(thumbnail: product.thumbnail),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _productTitle(title: product.title),
                  Gap.v(6),
                  _productRating(rating: product.rating),
                  Gap.v(8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            (product.hasDiscount
                                ? _discound(
                                    realPrice: product.realPrice,
                                    discountPercentage:
                                        product.discountPercentage)
                                : Gap.all(0)),
                            Gap.v(2),
                            _productPrice(price: product.price),
                          ],
                        ),
                      ),
                      if (onDelete != null) _deleteIconButton(onTap: onDelete),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deleteIconButton({required onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.delete_outline,
          size: 18,
          color: Colors.redAccent,
        ),
      ),
    );
  }

  Widget _productPrice({required price}) {
    return Text(
      '\$${price.toStringAsFixed(2)}',
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFFFF6B35),
      ),
    );
  }

  Widget _productRating({required rating}) {
    return Row(
      children: [
        const Icon(
          Icons.star_rounded,
          size: 14,
          color: Color(0xFFFFA726),
        ),
        Gap.h(3),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _productTitle({required title}) {
    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
    );
  }

  Widget _thumbnail({required String thumbnail}) {
    final isLocal = !thumbnail.startsWith('http');

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: AspectRatio(
        aspectRatio: 1,
        child: isLocal
            ? Image.file(
                File(thumbnail),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _thumbnailError(),
              )
            : CachedNetworkImage(
                imageUrl: thumbnail,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.grey.shade100),
                errorWidget: (_, __, ___) => _thumbnailError(),
              ),
      ),
    );
  }

  Widget _thumbnailError() {
    return Container(
      color: Colors.grey.shade100,
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  Widget _discound({required realPrice, required discountPercentage}) {
    return Row(children: [
      Text(
        '\$${realPrice.toStringAsFixed(2)}}',
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
          decoration: TextDecoration.lineThrough,
        ),
      ),
      Gap.h(3),
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(children: [
          Text(
            '-${discountPercentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade600,
            ),
          ),
          Gap.h(2),
          Icon(
            Icons.confirmation_number_outlined,
            color: Colors.red.shade600,
            size: 15,
          )
        ]),
      ),
    ]);
  }
}
