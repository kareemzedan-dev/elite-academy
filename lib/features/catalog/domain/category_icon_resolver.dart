import 'package:flutter/material.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// Resolves API category `icon` + `iconType` into a displayable remote URL
/// or Material [IconData].
///
/// Live guest API currently returns preset keys, e.g.:
/// `{ "icon": "code", "iconType": "preset" }` — not an http(s) URL.
class CategoryIconResolver {
  CategoryIconResolver._();

  static const _tag = '[CategoryIconDebug]';

  /// Known backend preset keys → Material icons.
  static const Map<String, IconData> presetIcons = {
    'code': Icons.code_rounded,
    'palette': Icons.palette_rounded,
    'briefcase': Icons.work_rounded,
    'translate': Icons.translate_rounded,
    'calculator': Icons.calculate_rounded,
    'book': Icons.menu_book_rounded,
    'school': Icons.school_rounded,
    'science': Icons.science_rounded,
    'music': Icons.music_note_rounded,
    'sports': Icons.sports_soccer_rounded,
    'language': Icons.translate_rounded,
    'design': Icons.palette_rounded,
    'business': Icons.work_rounded,
    'math': Icons.calculate_rounded,
    'programming': Icons.code_rounded,
  };

  static ResolvedCategoryIcon resolve({
    required String categoryId,
    String? rawIcon,
    String? iconType,
  }) {
    final icon = rawIcon?.trim();
    final type = iconType?.trim().toLowerCase();
    final normalizedUrl = AppRemoteImage.normalizeUrl(icon);
    final isNetwork = AppRemoteImage.isUsableNetworkUrl(normalizedUrl);

    debugPrint(
      '$_tag resolve id=$categoryId rawIcon=$rawIcon iconType=$iconType '
      'normalized=$normalizedUrl isNetwork=$isNetwork',
    );

    // Custom / uploaded icons: prefer network URL when present.
    if (isNetwork) {
      return ResolvedCategoryIcon(iconUrl: normalizedUrl);
    }

    // Explicit preset, or a known preset key that is not a URL.
    final presetKey = icon?.toLowerCase();
    final mapped = presetKey == null ? null : presetIcons[presetKey];
    if (mapped != null || type == 'preset') {
      final iconData = mapped ?? Icons.school_rounded;
      debugPrint(
        '$_tag preset mapped id=$categoryId key=$presetKey → $iconData',
      );
      return ResolvedCategoryIcon(iconData: iconData);
    }

    debugPrint(
      '$_tag no usable icon id=$categoryId — falling back to school',
    );
    return const ResolvedCategoryIcon(iconData: Icons.school_rounded);
  }
}

class ResolvedCategoryIcon {
  const ResolvedCategoryIcon({this.iconUrl, this.iconData})
      : assert(iconUrl != null || iconData != null);

  final String? iconUrl;
  final IconData? iconData;
}
