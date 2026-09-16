import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/authentication/domain/entities/phone_country.dart';

class PhoneCountryFlag extends StatelessWidget {
  const PhoneCountryFlag({
    super.key,
    required this.country,
    this.size,
  });

  final PhoneCountry country;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final side = size ?? AppSizes.w24;
    if (country.isJordan) {
      return SvgPicture.asset(
        AssetsManager.flagJordan,
        width: side,
        height: side,
        matchTextDirection: false,
      );
    }
    return SizedBox(
      width: side,
      height: side,
      child: Center(
        child: Text(
          country.flagEmoji,
          style: TextStyle(fontSize: side * 0.78, height: 1),
        ),
      ),
    );
  }
}
