import 'package:flutter/material.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel() {
    _courses = CatalogDemoData.allCourses
        .map((course) => course.copyWith(isFavorite: true))
        .take(4)
        .toList();
  }

  late List<CourseCardData> _courses;
  String _query = '';

  String get query => _query;

  List<CourseCardData> get courses => List.unmodifiable(_courses);

  bool get isEmpty => _courses.isEmpty;

  void updateQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void toggleFavorite(CourseCardData course) {
    _courses = _courses
        .where((item) => item.titleKey != course.titleKey)
        .toList();
    notifyListeners();
  }
}
