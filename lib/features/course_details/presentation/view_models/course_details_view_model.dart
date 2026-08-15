import 'package:flutter/material.dart';
import 'package:elite_academy/features/course_details/domain/course_details_demo_data.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';

class CourseDetailsViewModel extends ChangeNotifier {
  CourseDetailsViewModel({CourseDetailsData? data})
      : _data = data ?? CourseDetailsDemoData.demo {
    _expandedSectionIds.add(_data.sections.first.id);
  }

  final CourseDetailsData _data;
  CourseDetailsTab _tab = CourseDetailsTab.about;
  final Set<String> _expandedSectionIds = {};
  bool _isFavorite = false;

  CourseDetailsData get data => _data;
  CourseDetailsTab get tab => _tab;
  bool get isFavorite => _isFavorite;

  bool isSectionExpanded(String id) => _expandedSectionIds.contains(id);

  void selectTab(CourseDetailsTab value) {
    if (_tab == value) return;
    _tab = value;
    notifyListeners();
  }

  void toggleSection(String id) {
    if (_expandedSectionIds.contains(id)) {
      _expandedSectionIds.remove(id);
    } else {
      _expandedSectionIds.add(id);
    }
    notifyListeners();
  }

  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    notifyListeners();
  }
}
