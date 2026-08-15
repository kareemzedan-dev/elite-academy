import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

class LanguageLogo extends StatelessWidget {
  const LanguageLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AssetsManager.appLogo,
      width: AppSizes.w88,
      height: AppSizes.h(102),
      fit: BoxFit.contain,
    );
  }
}
