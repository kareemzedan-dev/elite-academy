import 'package:equatable/equatable.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/continue_course.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class HomeState extends Equatable {
  const HomeState({
    this.searchQuery = '',
    this.bannerIndex = 0,
    this.banners = const [],
    this.continueCourse,
    this.categories = const [],
    this.featuredCourses = const [],
    this.recommendedCourses = const [],
    this.supportBadge = 0,
    this.notificationBadge = 0,
    this.isLoading = true,
  });

  final String searchQuery;
  final int bannerIndex;
  final List<BannerEntity> banners;
  final ContinueCourse? continueCourse;
  final List<CategoryItem> categories;
  final List<CourseCardData> featuredCourses;
  final List<CourseCardData> recommendedCourses;
  final int supportBadge;
  final int notificationBadge;
  final bool isLoading;

  HomeState copyWith({
    String? searchQuery,
    int? bannerIndex,
    List<BannerEntity>? banners,
    ContinueCourse? continueCourse,
    bool clearContinueCourse = false,
    List<CategoryItem>? categories,
    List<CourseCardData>? featuredCourses,
    List<CourseCardData>? recommendedCourses,
    int? supportBadge,
    int? notificationBadge,
    bool? isLoading,
  }) {
    return HomeState(
      searchQuery: searchQuery ?? this.searchQuery,
      bannerIndex: bannerIndex ?? this.bannerIndex,
      banners: banners ?? this.banners,
      continueCourse: clearContinueCourse
          ? null
          : (continueCourse ?? this.continueCourse),
      categories: categories ?? this.categories,
      featuredCourses: featuredCourses ?? this.featuredCourses,
      recommendedCourses: recommendedCourses ?? this.recommendedCourses,
      supportBadge: supportBadge ?? this.supportBadge,
      notificationBadge: notificationBadge ?? this.notificationBadge,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        searchQuery,
        bannerIndex,
        banners,
        continueCourse,
        categories,
        featuredCourses,
        recommendedCourses,
        supportBadge,
        notificationBadge,
        isLoading,
      ];
}
