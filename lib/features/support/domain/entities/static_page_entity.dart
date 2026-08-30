class StaticPageEntity {
  const StaticPageEntity({
    required this.slug,
    required this.content,
    this.title,
  });

  final String slug;
  final String content;
  final String? title;
}
