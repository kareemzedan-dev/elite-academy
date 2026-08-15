import 'package:flutter/material.dart';
import 'package:elite_academy/features/course_home/domain/course_home_demo_data.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';

class CourseHomeViewModel extends ChangeNotifier {
  CourseHomeViewModel({CourseHomeData? data})
      : data = data ?? CourseHomeDemoData.demo,
        _userRating = (data ?? CourseHomeDemoData.demo).userRating {
    final sections = this.data.sections;
    if (sections.isNotEmpty) {
      _expandedIds.add(sections.first.id);
    }
  }

  final CourseHomeData data;

  CourseHomeTab _tab = CourseHomeTab.content;
  final Set<String> _expandedIds = {};
  double _userRating;

  CourseHomeTab get tab => _tab;
  double get userRating => _userRating;

  bool isExpanded(String sectionId) => _expandedIds.contains(sectionId);

  void selectTab(CourseHomeTab value) {
    if (_tab == value) return;
    _tab = value;
    notifyListeners();
  }

  void toggleSection(String sectionId) {
    if (_expandedIds.contains(sectionId)) {
      _expandedIds.remove(sectionId);
    } else {
      _expandedIds.add(sectionId);
    }
    notifyListeners();
  }

  void updateUserRating(double value) {
    _userRating = value;
    notifyListeners();
  }
}
