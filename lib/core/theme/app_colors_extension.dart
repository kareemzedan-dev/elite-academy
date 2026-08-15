import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.primary,
    required this.accent,
    required this.surface,
    required this.sheet,
    required this.scaffoldBackground,
    required this.onSurface,
    required this.subtitle,
    required this.tileBackground,
    required this.tileSelectedBackground,
    required this.tileBorder,
    required this.tileSelectedBorder,
    required this.handle,
    required this.buttonBackground,
    required this.buttonForeground,
    required this.radioSelected,
    required this.radioUnselected,
    required this.divider,
  });

  final Color primary;
  final Color accent;
  final Color surface;
  final Color sheet;
  final Color scaffoldBackground;
  final Color onSurface;
  final Color subtitle;
  final Color tileBackground;
  final Color tileSelectedBackground;
  final Color tileBorder;
  final Color tileSelectedBorder;
  final Color handle;
  final Color buttonBackground;
  final Color buttonForeground;
  final Color radioSelected;
  final Color radioUnselected;
  final Color divider;

  static const AppColorsExtension light = AppColorsExtension(
    primary: ColorsManager.primary,
    accent: ColorsManager.accent,
    surface: ColorsManager.surface,
    sheet: ColorsManager.sheet,
    scaffoldBackground: ColorsManager.primary,
    onSurface: ColorsManager.primary,
    subtitle: ColorsManager.gray,
    tileBackground: ColorsManager.unselectedTile,
    tileSelectedBackground: ColorsManager.selectedTile,
    tileBorder: ColorsManager.stroke,
    tileSelectedBorder: ColorsManager.primary,
    handle: ColorsManager.handle,
    buttonBackground: ColorsManager.primary,
    buttonForeground: ColorsManager.white,
    radioSelected: ColorsManager.primary,
    radioUnselected: ColorsManager.handle,
    divider: ColorsManager.stroke,
  );

  static const AppColorsExtension dark = AppColorsExtension(
    primary: ColorsManager.white,
    accent: ColorsManager.accentDark,
    surface: ColorsManager.surfaceDark,
    sheet: ColorsManager.sheetDark,
    scaffoldBackground: ColorsManager.backgroundDark,
    onSurface: ColorsManager.white,
    subtitle: ColorsManager.grayDark,
    tileBackground: ColorsManager.unselectedTileDark,
    tileSelectedBackground: ColorsManager.selectedTileDark,
    tileBorder: ColorsManager.strokeDark,
    tileSelectedBorder: ColorsManager.accentDark,
    handle: ColorsManager.handleDark,
    buttonBackground: ColorsManager.accent,
    buttonForeground: ColorsManager.primaryDark,
    radioSelected: ColorsManager.accentDark,
    radioUnselected: ColorsManager.handleDark,
    divider: ColorsManager.strokeDark,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? accent,
    Color? surface,
    Color? sheet,
    Color? scaffoldBackground,
    Color? onSurface,
    Color? subtitle,
    Color? tileBackground,
    Color? tileSelectedBackground,
    Color? tileBorder,
    Color? tileSelectedBorder,
    Color? handle,
    Color? buttonBackground,
    Color? buttonForeground,
    Color? radioSelected,
    Color? radioUnselected,
    Color? divider,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      surface: surface ?? this.surface,
      sheet: sheet ?? this.sheet,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      onSurface: onSurface ?? this.onSurface,
      subtitle: subtitle ?? this.subtitle,
      tileBackground: tileBackground ?? this.tileBackground,
      tileSelectedBackground:
          tileSelectedBackground ?? this.tileSelectedBackground,
      tileBorder: tileBorder ?? this.tileBorder,
      tileSelectedBorder: tileSelectedBorder ?? this.tileSelectedBorder,
      handle: handle ?? this.handle,
      buttonBackground: buttonBackground ?? this.buttonBackground,
      buttonForeground: buttonForeground ?? this.buttonForeground,
      radioSelected: radioSelected ?? this.radioSelected,
      radioUnselected: radioUnselected ?? this.radioUnselected,
      divider: divider ?? this.divider,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      sheet: Color.lerp(sheet, other.sheet, t)!,
      scaffoldBackground:
          Color.lerp(scaffoldBackground, other.scaffoldBackground, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      subtitle: Color.lerp(subtitle, other.subtitle, t)!,
      tileBackground: Color.lerp(tileBackground, other.tileBackground, t)!,
      tileSelectedBackground: Color.lerp(
        tileSelectedBackground,
        other.tileSelectedBackground,
        t,
      )!,
      tileBorder: Color.lerp(tileBorder, other.tileBorder, t)!,
      tileSelectedBorder:
          Color.lerp(tileSelectedBorder, other.tileSelectedBorder, t)!,
      handle: Color.lerp(handle, other.handle, t)!,
      buttonBackground:
          Color.lerp(buttonBackground, other.buttonBackground, t)!,
      buttonForeground:
          Color.lerp(buttonForeground, other.buttonForeground, t)!,
      radioSelected: Color.lerp(radioSelected, other.radioSelected, t)!,
      radioUnselected: Color.lerp(radioUnselected, other.radioUnselected, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}
