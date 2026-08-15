import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class StylesManager {
  StylesManager._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double height = 1.4,
  }) {
    return GoogleFonts.cairo(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle titleBold(Color color) => _style(
        fontSize: AppSizes.sp22,
        fontWeight: bold,
        color: color,
        height: 1.35,
      );

  static TextStyle subtitleRegular(Color color) => _style(
        fontSize: AppSizes.sp14,
        fontWeight: regular,
        color: color,
        height: 1.5,
      );

  static TextStyle languageLabel(Color color) => _style(
        fontSize: AppSizes.sp16,
        fontWeight: bold,
        color: color,
        height: 1.3,
      );

  static TextStyle buttonLabel(Color color) => _style(
        fontSize: AppSizes.sp16,
        fontWeight: bold,
        color: color,
        height: 1.2,
      );

  static TextStyle get s14RegularGray => _style(
        fontSize: 14,
        fontWeight: regular,
        color: ColorsManager.gray,
      );

  static TextStyle get s16BoldPrimary => _style(
        fontSize: 16,
        fontWeight: bold,
        color: ColorsManager.primary,
      );

  static TextStyle get s22BoldPrimary => _style(
        fontSize: 22,
        fontWeight: bold,
        color: ColorsManager.primary,
      );
}
