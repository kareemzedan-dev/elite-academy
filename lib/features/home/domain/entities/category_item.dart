import 'package:flutter/material.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    this.nameEn,
    required this.courseCount,
    required this.accentColor,
    this.iconUrl,
    this.iconAsset,
    this.iconData,
  }) : assert(
          iconUrl != null || iconAsset != null || iconData != null,
          'Provide iconUrl, iconAsset, or iconData',
        );

  final String id;

  /// Arabic (or default) name from API `name` / `nameAr`.
  final String name;

  /// English name from API `nameEn`.
  final String? nameEn;

  /// Remote icon URL when API returns a custom/uploaded image.
  ///
  /// Live catalog currently uses `iconType: "preset"` with keys like `code`
  /// — those are mapped to [iconData], not this field.
  final String? iconUrl;

  final String? iconAsset;
  final IconData? iconData;
  final int courseCount;
  final Color accentColor;

  /// Resolves the display name from API fields for [locale].
  ///
  /// English → `nameEn` (fallback: [name])
  /// Arabic (and other) → [name]
  ///
  /// Call from `build` so EasyLocalization locale changes rebuild immediately.
  String localizedName(Locale locale) {
    if (locale.languageCode.toLowerCase().startsWith('en')) {
      final en = nameEn?.trim();
      if (en != null && en.isNotEmpty) return en;
    }
    return name;
  }
}
