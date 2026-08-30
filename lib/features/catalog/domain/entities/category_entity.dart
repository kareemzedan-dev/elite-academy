class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    this.nameAr,
    this.nameEn,
    this.icon,
    this.iconType,
    required this.order,
    this.courseCount = 0,
  });

  final String id;

  /// Default/primary name from the API (`name`). Often Arabic.
  final String name;

  /// Explicit Arabic name when the API provides `nameAr`.
  final String? nameAr;

  /// English name from the API (`nameEn`).
  final String? nameEn;

  /// Raw API icon value: preset key (`code`) or URL/path.
  final String? icon;

  /// API `iconType` — e.g. `preset` or `custom` / `url`.
  final String? iconType;

  final int order;

  /// Number of courses in this category.
  ///
  /// Populated from the Category payload when the API provides a count field,
  /// otherwise enriched from `GET /guest/courses` pagination (`total` filtered
  /// by `categoryId`).
  final int courseCount;

  /// Arabic label: prefer `nameAr`, then `name`.
  String get arabicName {
    final ar = nameAr?.trim();
    if (ar != null && ar.isNotEmpty) return ar;
    return name;
  }

  /// English label: prefer `nameEn`, then fall back to Arabic/`name`.
  String get englishName {
    final en = nameEn?.trim();
    if (en != null && en.isNotEmpty) return en;
    return arabicName;
  }

  /// Picks the API field for the given language code (`ar` / `en`).
  String localizedName(String languageCode) {
    if (languageCode.toLowerCase().startsWith('en')) return englishName;
    return arabicName;
  }
}
