import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Theme-aware shimmer wrapper (light/dark).
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  static Color baseColor(BuildContext context) {
    return context.isDarkMode
        ? const Color(0xFF2C2C2E)
        : const Color(0xFFE6E6E8);
  }

  static Color highlightColor(BuildContext context) {
    return context.isDarkMode
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFF4F4F5);
  }

  static Color boneColor(BuildContext context) {
    return context.isDarkMode
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFE6E6E8);
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor(context),
      highlightColor: highlightColor(context),
      child: child,
    );
  }
}

/// Rectangular skeleton bone. Uses [AlignmentDirectional] / RTL-safe parents.
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.margin,
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: AppShimmer.boneColor(context),
        borderRadius: borderRadius ?? BorderRadius.circular(AppSizes.r8),
      ),
    );
  }
}

/// Circular skeleton bone (avatars / icon wells).
class AppShimmerCircle extends StatelessWidget {
  const AppShimmerCircle({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppShimmer.boneColor(context),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Text-line bone with optional fractional width (0–1 of parent).
class AppShimmerLine extends StatelessWidget {
  const AppShimmerLine({
    super.key,
    this.width,
    this.height,
    this.widthFactor,
    this.borderRadius,
  });

  final double? width;
  final double? height;
  final double? widthFactor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final line = AppShimmerBox(
      width: width,
      height: height ?? AppSizes.h(12),
      borderRadius: borderRadius ?? BorderRadius.circular(AppSizes.rFull),
    );

    if (widthFactor == null) return line;

    return FractionallySizedBox(
      widthFactor: widthFactor!.clamp(0.05, 1.0),
      alignment: AlignmentDirectional.centerStart,
      child: line,
    );
  }
}
