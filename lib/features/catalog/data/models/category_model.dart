import 'package:flutter/foundation.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.nameAr,
    super.nameEn,
    super.icon,
    super.iconType,
    required super.order,
    super.courseCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    final nameArRaw = json['nameAr']?.toString().trim();
    final nameEnRaw = json['nameEn']?.toString().trim();
    final rawIconField = json['icon'] ??
        json['iconUrl'] ??
        json['icon_url'] ??
        json['image'] ??
        json['imageUrl'];
    final icon = _parseIcon(rawIconField);
    final iconType = json['iconType']?.toString().trim() ??
        json['icon_type']?.toString().trim();

    debugPrint(
      '[CategoryIconDebug] fromJson keys=${json.keys.toList()} '
      'rawIconField=$rawIconField '
      'rawIconType=${json['iconType']} '
      'parsedIcon=$icon parsedIconType=$iconType',
    );

    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: name,
      nameAr: (nameArRaw == null || nameArRaw.isEmpty) ? null : nameArRaw,
      nameEn: (nameEnRaw == null || nameEnRaw.isEmpty) ? null : nameEnRaw,
      icon: icon,
      iconType: (iconType == null || iconType.isEmpty) ? null : iconType,
      order: _asInt(json['order']),
      courseCount: _parseCourseCount(json),
    );
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? nameEn,
    String? icon,
    String? iconType,
    int? order,
    int? courseCount,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      icon: icon ?? this.icon,
      iconType: iconType ?? this.iconType,
      order: order ?? this.order,
      courseCount: courseCount ?? this.courseCount,
    );
  }

  /// Accepts a string URL/preset key, or a nested object `{ url / path / key }`.
  static String? _parseIcon(dynamic raw) {
    if (raw == null) return null;

    if (raw is String) {
      final value = raw.trim();
      return value.isEmpty ? null : value;
    }

    if (raw is Map) {
      final nested = raw['url'] ??
          raw['path'] ??
          raw['src'] ??
          raw['key'] ??
          raw['name'] ??
          raw['icon'];
      final value = nested?.toString().trim();
      if (value == null || value.isEmpty) return null;
      return value;
    }

    final value = raw.toString().trim();
    if (value.isEmpty || value == 'null') return null;
    return value;
  }

  /// Prefer explicit API count fields when present (forward-compatible).
  static int _parseCourseCount(Map<String, dynamic> json) {
    final direct =
        json['courseCount'] ?? json['coursesCount'] ?? json['courses_count'];
    if (direct != null) return _asInt(direct);

    final countObj = json['_count'];
    if (countObj is Map) {
      final nested = countObj['courses'] ?? countObj['course'];
      if (nested != null) return _asInt(nested);
    }

    final courses = json['courses'];
    if (courses is List) return courses.length;

    return 0;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
