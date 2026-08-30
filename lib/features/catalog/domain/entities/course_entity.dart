class CourseEntity {
  const CourseEntity({
    required this.id,
    required this.title,
    this.slug,
    this.categoryId,
    required this.price,
    required this.currency,
    required this.ratingAvg,
    required this.ratingCount,
    this.thumbnailUrl,
    required this.isFeatured,
    required this.isRecommended,
    this.shortDescription,
  });

  final String id;
  final String title;
  final String? slug;
  final String? categoryId;
  final double price;
  final String currency;
  final double ratingAvg;
  final int ratingCount;
  final String? thumbnailUrl;
  final bool isFeatured;
  final bool isRecommended;
  final String? shortDescription;
}
