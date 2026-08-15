import 'package:flutter/material.dart';

class CourseRatingViewModel extends ChangeNotifier {
  CourseRatingViewModel({double initialRating = 0}) : _rating = initialRating;

  double _rating;
  String _comment = '';

  double get rating => _rating;
  String get comment => _comment;
  bool get canSubmit => _rating >= 1;

  void setRating(double value) {
    if (_rating == value) return;
    _rating = value;
    notifyListeners();
  }

  void setComment(String value) {
    _comment = value;
    notifyListeners();
  }
}
