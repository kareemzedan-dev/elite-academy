import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/continue_course.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel() {
    _loadDemoData();
  }

  String _searchQuery = '';
  int _bannerIndex = 1;

  String get searchQuery => _searchQuery;
  int get bannerIndex => _bannerIndex;

  late final List<String> banners;
  late final ContinueCourse continueCourse;
  late final List<CategoryItem> categories;
  late final List<CourseCardData> featuredCourses;
  late final List<CourseCardData> recommendedCourses;

  int get supportBadge => 1;
  int get notificationBadge => 3;

  void _loadDemoData() {
    banners = const [
      AssetsManager.homeBanner,
      AssetsManager.homeBanner,
      AssetsManager.homeBanner,
    ];

    continueCourse = const ContinueCourse(
      titleKey: 'home_course_digital_marketing',
      instructorKey: 'home_instructor_ahmed',
      imageAsset: AssetsManager.courseThumbnail,
      progress: 0.5,
      completedLectures: 10,
      totalLectures: 20,
    );

    // Home strip shows the first four categories.
    categories = CatalogDemoData.categories.take(4).toList();

    featuredCourses = CatalogDemoData.allCourses
        .where((c) => c.isBestSeller)
        .take(2)
        .toList();

    recommendedCourses = CatalogDemoData.allCourses.take(2).toList();
  }

  void updateSearch(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void onBannerChanged(int index) {
    if (_bannerIndex == index) return;
    _bannerIndex = index;
    notifyListeners();
  }
}
