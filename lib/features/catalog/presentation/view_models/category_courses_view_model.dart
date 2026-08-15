import 'package:flutter/material.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

class CategoryCoursesViewModel extends ChangeNotifier {
  CategoryCoursesViewModel({
    required this.category,
    String initialQuery = '',
  }) {
    _courses = CatalogDemoData.coursesForCategory(category.id);
    _query = initialQuery;
    searchController = TextEditingController(text: initialQuery);
    searchController.addListener(_onText);
  }

  final CategoryItem category;
  late final TextEditingController searchController;
  late final List<CourseCardData> _courses;
  String _query = '';

  String get query => _query;
  int get totalCount => category.courseCount;

  List<CourseCardData> get filteredCourses {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _courses;
    // Demo filter: keep cards when query is non-empty (titles are keys).
    return _courses;
  }

  void updateQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void _onText() {
    updateQuery(searchController.text);
  }

  @override
  void dispose() {
    searchController.removeListener(_onText);
    searchController.dispose();
    super.dispose();
  }
}
