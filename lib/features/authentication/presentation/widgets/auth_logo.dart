import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';


class AuthLogo extends StatelessWidget {
  const AuthLogo({
    super.key,
    this.size,
  });

  final double? size;

  @override
  Widget build(BuildContext context) {
    final logoSize = size ?? AppSizes.w(88);

    return Image.asset(
      AssetsManager.appLogo,
      width: logoSize,
      height: logoSize,
      fit: BoxFit.contain,
      matchTextDirection: false,
      errorBuilder: (context, error, stackTrace) {
        return AppIcon(
          Icons.shield_moon_outlined,
          size: logoSize * 0.7,
        );
      },

    );
  }
}
