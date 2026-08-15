import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// White home sheet with large rounded top corners only (no side notches).
class HomeSheetTopClipper extends CustomClipper<Path> {
  HomeSheetTopClipper({double? topRadius})
      : topRadius = topRadius ?? AppSizes.r32;

  final double topRadius;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final r = topRadius.clamp(0.0, w / 2).toDouble();

    return Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  bool shouldReclip(covariant HomeSheetTopClipper oldClipper) {
    return oldClipper.topRadius != topRadius;
  }
}
