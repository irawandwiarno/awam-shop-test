import 'package:flutter/material.dart';

class Gap extends StatelessWidget {
  final double width;
  final double height;

  const Gap(
      this.width,
      this.height, {
        super.key,
      });

  ///Horizon Left-Right Gap
  static Widget h(num size) {
    return SizedBox(width: size.toDouble());
  }
  ///Vertical Up-Down Gap
  static Widget v(num size) {
    return SizedBox(height: size.toDouble());
  }

  ///Horizon + Vertical Gap 1:1
  static Widget all(num size) {
    return SizedBox(
      width: size.toDouble(),
      height: size.toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
    );
  }
}