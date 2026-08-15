import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

/// Shared demo catalog data for Home + Categories + Search.
class CatalogDemoData {
  CatalogDemoData._();

  static const List<CategoryItem> categories = [
    CategoryItem(
      id: 'humanities',
      titleKey: 'home_category_humanities',
      iconAsset: AssetsManager.bookIcon,
      courseCount: 52,
      accentColor: Color(0xFF7A5C9E),
    ),
    CategoryItem(
      id: 'design',
      titleKey: 'home_category_design',
      iconAsset: AssetsManager.penIcon,
      courseCount: 36,
      accentColor: Color(0xFFD8667A),
    ),
    CategoryItem(
      id: 'business',
      titleKey: 'home_category_business',
      iconAsset: AssetsManager.briefcaseIcon,
      courseCount: 18,
      accentColor: Color(0xFF328078),
    ),
    CategoryItem(
      id: 'engineering',
      titleKey: 'home_category_engineering',
      iconAsset: AssetsManager.draftingIcon,
      courseCount: 24,
      accentColor: Color(0xFFD08A32),
    ),
    CategoryItem(
      id: 'languages',
      titleKey: 'home_category_languages',
      iconData: Icons.chat_bubble_rounded,
      courseCount: 16,
      accentColor: Color(0xFF5B8DEF),
    ),
    CategoryItem(
      id: 'science',
      titleKey: 'home_category_science',
      iconData: Icons.science_rounded,
      courseCount: 16,
      accentColor: Color(0xFF4CAF7A),
    ),
  ];

  static const List<CourseCardData> allCourses = [
    CourseCardData(
      titleKey: 'home_course_research_skills',
      imageAsset: AssetsManager.courseImage1,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      isBestSeller: true,
      isFavorite: false,
      categoryId: 'humanities',
    ),
    CourseCardData(
      titleKey: 'home_course_project_management',
      imageAsset: AssetsManager.courseImage2,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      isBestSeller: true,
      isFavorite: true,
      categoryId: 'business',
    ),
    CourseCardData(
      titleKey: 'home_course_graphic_design',
      imageAsset: AssetsManager.courseImage1,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      isBestSeller: true,
      isFavorite: false,
      categoryId: 'design',
    ),
    CourseCardData(
      titleKey: 'home_course_uiux',
      imageAsset: AssetsManager.courseImage2,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      isBestSeller: false,
      categoryId: 'design',
    ),
    CourseCardData(
      titleKey: 'home_course_digital_marketing',
      imageAsset: AssetsManager.courseImage1,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      isBestSeller: true,
      categoryId: 'business',
    ),
    CourseCardData(
      titleKey: 'home_course_data_analysis',
      imageAsset: AssetsManager.courseImage2,
      rating: 4.8,
      reviews: 5.0,
      price: '99.00',
      categoryId: 'science',
    ),
  ];

  static const List<String> suggestionKeys = [
    'search_suggestion_graphic',
    'search_suggestion_ux',
    'search_suggestion_ui',
    'search_suggestion_autocad',
  ];

  static List<CourseCardData> coursesForCategory(String categoryId) {
    final filtered =
        allCourses.where((c) => c.categoryId == categoryId).toList();
    if (filtered.isNotEmpty) return filtered;
    // Fallback demo so every category shows cards.
    return allCourses.take(4).toList();
  }
}
