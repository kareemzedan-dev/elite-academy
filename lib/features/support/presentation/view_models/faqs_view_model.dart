import 'package:flutter/material.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';
import 'package:elite_academy/features/support/domain/support_demo_data.dart';

class FaqsViewModel extends ChangeNotifier {
  int? _expandedIndex = 0;

  List<FaqItem> get items => SupportDemoData.faqs;
  int? get expandedIndex => _expandedIndex;

  void toggle(int index) {
    _expandedIndex = _expandedIndex == index ? null : index;
    notifyListeners();
  }
}
