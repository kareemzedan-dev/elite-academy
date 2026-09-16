import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// Poster for any video surface. Always paints an image (API, Bunny, or local fallback).
class VideoPosterImage extends StatelessWidget {
  const VideoPosterImage({
    super.key,
    required this.src,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.titleHint,
  });

  final String src;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? titleHint;

  @override
  Widget build(BuildContext context) {
    final resolved = src.trim().isEmpty ? AssetsManager.videoThum : src;
    return AppRemoteImage(
      src: resolved,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      matchTextDirection: false,
      placeholder: AssetsManager.videoThum,
      titleHint: titleHint,
      fallbackSeed: titleHint ?? resolved,
    );
  }
}
