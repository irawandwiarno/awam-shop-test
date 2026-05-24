import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shop_awan/helper/gap.dart';

class ProductDetailSkeleton extends StatelessWidget {
  const ProductDetailSkeleton({super.key});

  Widget skeletonBox({
    double? width,
    double? height,
    BorderRadius? radius,
  }) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius ?? BorderRadius.circular(6),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          skeletonBox(
            height: 350,
          ),
          Gap.v(20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skeletonBox(width: 70, height: 20),
                Gap.v(20),
                skeletonBox(width: 300, height: 20),
                Gap.v(20),
                skeletonBox(width: 200, height: 20),
                Gap.v(20),
                skeletonBox(width: 100, height: 40),
                Gap.v(20),
                skeletonBox(width: 400, height: 150),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
