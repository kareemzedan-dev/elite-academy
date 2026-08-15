import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/app_colors_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeApp {
  ThemeApp._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.cairo().fontFamily,
      primaryColor: ColorsManager.primary,
      scaffoldBackgroundColor: ColorsManager.primary,
      cardColor: ColorsManager.sheet,
      dividerColor: ColorsManager.stroke,
      splashColor: ColorsManager.transparent,
      highlightColor: ColorsManager.transparent,
      colorScheme: const ColorScheme.light(
        primary: ColorsManager.primary,
        secondary: ColorsManager.accent,
        surface: ColorsManager.sheet,
        onPrimary: ColorsManager.white,
        onSecondary: ColorsManager.primary,
        onSurface: ColorsManager.primary,
        error: Color(0xFFD2272F),
      ),
      textTheme: TextTheme(
        headlineMedium: StylesManager.s22BoldPrimary,
        bodyMedium: StylesManager.s14RegularGray,
        titleMedium: StylesManager.s16BoldPrimary,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppColorsExtension.light,
      ],
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.cairo().fontFamily,
      primaryColor: ColorsManager.accent,
      scaffoldBackgroundColor: ColorsManager.backgroundDark,
      cardColor: ColorsManager.sheetDark,
      dividerColor: ColorsManager.strokeDark,
      splashColor: ColorsManager.transparent,
      highlightColor: ColorsManager.transparent,
      colorScheme: const ColorScheme.dark(
        primary: ColorsManager.accent,
        secondary: ColorsManager.accentDark,
        surface: ColorsManager.sheetDark,
        onPrimary: ColorsManager.primaryDark,
        onSecondary: ColorsManager.primaryDark,
        onSurface: ColorsManager.white,
        error: Color(0xFFFF6B6B),
      ),
      textTheme: TextTheme(
        headlineMedium: StylesManager.s22BoldPrimary.copyWith(
          color: ColorsManager.white,
        ),
        bodyMedium: StylesManager.s14RegularGray.copyWith(
          color: ColorsManager.grayDark,
        ),
        titleMedium: StylesManager.s16BoldPrimary.copyWith(
          color: ColorsManager.white,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppColorsExtension.dark,
      ],
    );
  }
}
