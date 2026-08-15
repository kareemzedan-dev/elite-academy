import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/app_colors_extension.dart';

extension ThemeContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  AppColorsExtension get appColors =>
      theme.extension<AppColorsExtension>() ?? AppColorsExtension.light;

  bool get isDarkMode => theme.brightness == Brightness.dark;
}
