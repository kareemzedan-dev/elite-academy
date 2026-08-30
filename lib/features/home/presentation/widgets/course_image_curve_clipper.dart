import 'package:flutter/material.dart';

class CourseImageCurveClipper extends CustomClipper<Path> {
  const CourseImageCurveClipper({
    this.cornerRadius = 80,
    this.cutFraction = 1.0,
  });

  final double cornerRadius;
  final double cutFraction;

  @override
  Path getClip(Size size) {
    final width = size.width;
    final height = size.height;

    final radius = cornerRadius.clamp(
      0.0,
      size.shortestSide / 2,
    );

    // Increase the overall scoop size while keeping
    // exactly the same curve proportions.
    final cut = (size.shortestSide * cutFraction).clamp(
      0.0,
      size.shortestSide * 0.95,
    );

    final path = Path();

    // Top edge.
    path.moveTo(cut, 0);
    path.lineTo(width - radius, 0);

    // Top-right corner.
    path.quadraticBezierTo(
      width,
      0,
      width,
      radius,
    );

    // Right edge.
    path.lineTo(width, height - radius);

    // Bottom-right corner.
    path.quadraticBezierTo(
      width,
      height,
      width - radius,
      height,
    );

    // Bottom edge.
    path.lineTo(radius, height);

    // Bottom-left corner.
    path.quadraticBezierTo(
      0,
      height,
      0,
      height - radius,
    );

    // Left edge.
    final leftStart = cut * 0.78;

    path.lineTo(0, leftStart);

    // Same concave curve — only scaled larger.
    path.cubicTo(
      0,
      cut * 0.58,
      cut * 0.12,
      cut * 0.48,
      cut * 0.28,
      cut * 0.40,
    );

    path.cubicTo(
      cut * 0.43,
      cut * 0.32,
      cut * 0.48,
      cut * 0.18,
      cut * 0.48,
      0,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CourseImageCurveClipper oldClipper,
  ) {
    return oldClipper.cornerRadius != cornerRadius ||
        oldClipper.cutFraction != cutFraction;
  }
}