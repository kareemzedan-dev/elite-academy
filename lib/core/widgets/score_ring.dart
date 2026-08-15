import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';

/// Circular score ring used on quiz/assignment result cards.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.progress,
    required this.label,
    this.size,
    this.trackColor,
    this.progressColor = ColorsManager.primary,
    this.labelColor,
  });

  final double progress;
  final String label;
  final double? size;
  final Color? trackColor;
  final Color progressColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final dim = size ?? 64;
    return SizedBox(
      width: dim,
      height: dim,
      child: CustomPaint(
        painter: _ScoreRingPainter(
          progress: progress,
          color: progressColor,
          track: trackColor ?? ColorsManager.stroke,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: labelColor ?? ColorsManager.otpActiveBorder,
              fontSize: dim * 0.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  _ScoreRingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.1;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
