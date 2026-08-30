import 'package:elite_academy/features/support/domain/entities/static_page_entity.dart';

class StaticPageModel extends StaticPageEntity {
  const StaticPageModel({
    required super.slug,
    required super.content,
    super.title,
  });

  factory StaticPageModel.fromJson(Map<String, dynamic> json, String slug) {
    return StaticPageModel(
      slug: (json['slug'] ?? slug).toString(),
      title: json['title']?.toString(),
      content: (json['content'] ?? json['body'] ?? '').toString(),
    );
  }
}
