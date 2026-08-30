import 'package:elite_academy/core/utils/assets_manager.dart';

/// Local course cover fallbacks when the API has no usable thumbnail.
///
/// Prefer backend images. These assets are only used when [src] is missing,
/// empty, a placeholder host (e.g. example.com), or fails to load.
class CourseImagePlaceholders {
  CourseImagePlaceholders._();

  /// Clean education default (not the old digital-marketing cover).
  static const String defaultAsset = AssetsManager.coursePlaceholderDefault;

  static const String programming = AssetsManager.coursePlaceholderProgramming;
  static const String design = AssetsManager.coursePlaceholderDesign;
  static const String business = AssetsManager.coursePlaceholderBusiness;
  static const String languages = AssetsManager.coursePlaceholderLanguages;
  static const String mathematics = AssetsManager.coursePlaceholderMathematics;

  /// Stable pool used when category is unknown (still varies by seed).
  static const List<String> _pool = [
    programming,
    design,
    business,
    languages,
    mathematics,
    defaultAsset,
  ];

  /// Known seed category ids from the Elite Academy catalog (live API).
  static const Map<String, String> _categoryIdAssets = {
    '6a7f9814334ad150d5fbf482': programming, // Programming
    '6a7f9814334ad150d5fbf483': design, // Design
    '6a7f9814334ad150d5fbf484': business, // Business
    '6a7f9814334ad150d5fbf485': languages, // Languages
    '6a7f9814334ad150d5fbf486': mathematics, // Mathematics
  };

  /// Picks a professional local asset for a course without a valid remote image.
  static String resolve({
    String? categoryId,
    String? categoryHint,
    String? titleHint,
    String? seed,
  }) {
    final byId = categoryId?.trim();
    if (byId != null && byId.isNotEmpty) {
      final mapped = _categoryIdAssets[byId];
      if (mapped != null) return mapped;
    }

    final byHint = _matchKeywords(
      '${categoryHint ?? ''} ${titleHint ?? ''}',
    );
    if (byHint != null) return byHint;

    final key = (seed ?? categoryId ?? titleHint ?? '').trim();
    if (key.isEmpty) return defaultAsset;
    return _pool[key.hashCode.abs() % _pool.length];
  }

  static String? _matchKeywords(String raw) {
    final text = raw.toLowerCase().trim();
    if (text.isEmpty) return null;

    if (_containsAny(text, const [
      'program',
      'coding',
      'developer',
      'flutter',
      'software',
      'code',
      'برمجة',
      'مطور',
    ])) {
      return programming;
    }
    if (_containsAny(text, const [
      'design',
      'ui',
      'ux',
      'graphic',
      'palette',
      'تصميم',
    ])) {
      return design;
    }
    if (_containsAny(text, const [
      'business',
      'management',
      'marketing',
      'finance',
      'briefcase',
      'أعمال',
      'إدارة',
      'تسويق',
    ])) {
      return business;
    }
    if (_containsAny(text, const [
      'language',
      'english',
      'arabic',
      'translate',
      'لغات',
      'لغة',
    ])) {
      return languages;
    }
    if (_containsAny(text, const [
      'math',
      'calculus',
      'algebra',
      'calculator',
      'رياضيات',
      'تفاضل',
    ])) {
      return mathematics;
    }
    return null;
  }

  static bool _containsAny(String text, List<String> needles) {
    for (final needle in needles) {
      if (text.contains(needle)) return true;
    }
    return false;
  }
}
