import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Renders an SVG/PNG asset without RTL mirroring.
///
/// Use [color] only for single-fill icons. Multi-color assets (e.g. edit)
/// should omit [color] so their designed fills are preserved.
/// Prefer the named constructors so auth icons share one responsive size.
class AppAssetIcon extends StatelessWidget {
  const AppAssetIcon(
    this.asset, {
    super.key,
    this.size,
    this.color,
    this.fit = BoxFit.contain,
  }) : _sizeToken = null;

  /// Text-field icons — [AppSizes.iconField].
  const AppAssetIcon.field(
    this.asset, {
    super.key,
    this.color,
  })  : size = null,
        fit = BoxFit.contain,
        _sizeToken = _IconSizeToken.field;

  /// Button / toggle icons — [AppSizes.iconAction].
  const AppAssetIcon.action(
    this.asset, {
    super.key,
    this.color,
  })  : size = null,
        fit = BoxFit.contain,
        _sizeToken = _IconSizeToken.action;

  /// Chip control icons — [AppSizes.iconChip].
  const AppAssetIcon.chip(
    this.asset, {
    super.key,
    this.color,
  })  : size = null,
        fit = BoxFit.contain,
        _sizeToken = _IconSizeToken.chip;

  /// Feature / header illustrations — [AppSizes.iconFeature].
  const AppAssetIcon.feature(
    this.asset, {
    super.key,
    this.color,
  })  : size = null,
        fit = BoxFit.contain,
        _sizeToken = _IconSizeToken.feature;

  final String asset;
  final double? size;
  final Color? color;
  final BoxFit fit;
  final _IconSizeToken? _sizeToken;

  bool get _isSvg => asset.toLowerCase().endsWith('.svg');

  double get _resolvedSize {
    switch (_sizeToken) {
      case _IconSizeToken.field:
        return AppSizes.iconField;
      case _IconSizeToken.action:
        return AppSizes.iconAction;
      case _IconSizeToken.chip:
        return AppSizes.iconChip;
      case _IconSizeToken.feature:
        return AppSizes.iconFeature;
      case null:
        return size ?? AppSizes.iconField;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = _resolvedSize;

    // Square layout box; [BoxFit.contain] keeps the asset aspect ratio.
    // Force LTR so ambient RTL never mirrors the glyph (matchTextDirection
    // alone is not enough if a parent applies directional transforms).
    final child = Directionality(
      textDirection: TextDirection.ltr,
      child: _isSvg
          ? SvgPicture.asset(
              asset,
              width: iconSize,
              height: iconSize,
              fit: fit,
              matchTextDirection: false,
              colorFilter: color == null
                  ? null
                  : ColorFilter.mode(color!, BlendMode.srcIn),
            )
          : Image.asset(
              asset,
              width: iconSize,
              height: iconSize,
              fit: fit,
              matchTextDirection: false,
              color: color,
              colorBlendMode: color == null ? null : BlendMode.srcIn,
            ),
    );

    return SizedBox(
      width: iconSize,
      height: iconSize,
      child: Center(child: child),
    );
  }
}

enum _IconSizeToken { field, action, chip, feature }
