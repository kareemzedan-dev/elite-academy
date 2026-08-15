import 'package:flutter/material.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';
import 'package:elite_academy/features/learning/domain/learning_demo_data.dart';

class LearningViewModel extends ChangeNotifier {
  LearningViewModel({
    List<LearningCourse>? courses,
    this.supportBadge = 1,
    this.notificationBadge = 3,
  }) : _courses = List.unmodifiable(courses ?? LearningDemoData.courses);

  final List<LearningCourse> _courses;
  final int supportBadge;
  final int notificationBadge;

  LearningFilter _filter = LearningFilter.all;
  final Set<String> _favoriteIds = {};

  LearningFilter get filter => _filter;
  bool get isEmpty => _courses.isEmpty;

  List<LearningCourse> get visibleCourses {
    final filtered = switch (_filter) {
      LearningFilter.all => _courses,
      LearningFilter.inProgress => _courses
          .where((c) => c.status == LearningCourseStatus.inProgress)
          .toList(),
      LearningFilter.completed => _courses
          .where((c) => c.status == LearningCourseStatus.completed)
          .toList(),
    };

    return filtered
        .map(
          (c) => LearningCourse(
            id: c.id,
            titleKey: c.titleKey,
            imageAsset: c.imageAsset,
            rating: c.rating,
            maxRating: c.maxRating,
            lecturesCount: c.lecturesCount,
            progress: c.progress,
            status: c.status,
            isFavorite: _favoriteIds.contains(c.id) || c.isFavorite,
          ),
        )
        .toList();
  }

  void selectFilter(LearningFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }
}
