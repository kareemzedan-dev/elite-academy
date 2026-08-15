import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class OnboardingImage extends StatelessWidget {
  const OnboardingImage({
    super.key,
    required this.assetPath,
  });

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final width = _imageWidth();

    return SizedBox(
      width: width,
      child: Image.asset(
        assetPath,
        width: width,
        fit: BoxFit.contain,
        alignment: Alignment.center,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
      ),
    );
  }

  double _imageWidth() {
    final base = AppSizes.screenWidth * (AppSizes.isMobile ? 0.7 : 0.4);
    final maxWidth = AppSizes.screenHeight * 0.36;
    final minWidth = AppSizes.w(200);
    if (base < minWidth) return minWidth;
    if (base > maxWidth) return maxWidth;
    return base;
  }
}
