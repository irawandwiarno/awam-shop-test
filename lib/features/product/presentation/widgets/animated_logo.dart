import 'package:flutter/material.dart';
import 'package:shop_awan/core/constants/app_images.dart';

class AnimatedLogo extends StatefulWidget {
  const AnimatedLogo({super.key});

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo> {
  bool animate = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() {
        animate = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: animate ? Offset.zero : const Offset(0, 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: animate ? 1 : 0,
        duration: const Duration(milliseconds: 700),
        child: Image.asset(
          AppImages.logoWhite,
          width: 100,
        ),
      ),
    );
  }
}