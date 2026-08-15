import 'package:flutter/material.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.titleKey,
    required this.courseCount,
    required this.accentColor,
    this.iconAsset,
    this.iconData,
  }) : assert(
          iconAsset != null || iconData != null,
          'Provide iconAsset or iconData',
        );

  final String id;
  final String titleKey;
  final String? iconAsset;
  final IconData? iconData;
  final int courseCount;
  final Color accentColor;
}
