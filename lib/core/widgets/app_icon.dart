import 'package:flutter/material.dart';

/// Icon that never mirrors with RTL. Use for decorative assets/glyphs.
/// Navigation arrows should pick the correct [IconData] per locale instead
/// of relying on [IconData.matchTextDirection] flipping.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
  });

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color,
      textDirection: TextDirection.ltr,
    );
  }
}

/// Back chevron that matches locale without flipping a single glyph.
/// Arabic (RTL): points right. English (LTR): points left.
class AppBackIcon extends StatelessWidget {
  const AppBackIcon({
    super.key,
    this.size,
    this.color,
  });

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return AppIcon(
      isRtl ? Icons.chevron_right : Icons.chevron_left,
      size: size,
      color: color,
    );
  }
}

/// Forward chevron for primary actions without glyph mirroring.
/// Arabic (RTL): points left. English (LTR): points right.
class AppForwardIcon extends StatelessWidget {
  const AppForwardIcon({
    super.key,
    this.size,
    this.color,
  });

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return AppIcon(
      isRtl ? Icons.arrow_back : Icons.arrow_forward,
      size: size,
      color: color,
    );
  }
}
