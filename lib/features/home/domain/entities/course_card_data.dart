class CourseCardData {
  const CourseCardData({
    this.id,
    required this.titleKey,
    required this.imageAsset,
    required this.rating,
    required this.reviews,
    required this.price,
    this.isFavorite = false,
    this.isBestSeller = false,
    this.categoryId,
  });

  final String? id;
  final String titleKey;
  final String imageAsset;
  final double rating;
  final double reviews;
  final String price;
  final bool isFavorite;
  final bool isBestSeller;
  final String? categoryId;

  CourseCardData copyWith({
    String? id,
    String? titleKey,
    String? imageAsset,
    double? rating,
    double? reviews,
    String? price,
    bool? isFavorite,
    bool? isBestSeller,
    String? categoryId,
  }) {
    return CourseCardData(
      id: id ?? this.id,
      titleKey: titleKey ?? this.titleKey,
      imageAsset: imageAsset ?? this.imageAsset,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      price: price ?? this.price,
      isFavorite: isFavorite ?? this.isFavorite,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      categoryId: categoryId ?? this.categoryId,
    );
  }
}
