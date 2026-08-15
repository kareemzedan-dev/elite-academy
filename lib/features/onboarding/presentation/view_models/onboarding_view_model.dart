import 'package:flutter/material.dart';
import 'package:elite_academy/core/services/onboarding_service.dart';
import 'package:elite_academy/features/onboarding/domain/entities/onboarding_page_data.dart';

class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({
    int initialPage = 0,
    List<OnboardingPageData>? pages,
  })  : _currentPage = initialPage,
        pages = pages ?? OnboardingPageData.pages;

  final List<OnboardingPageData> pages;

  int _currentPage;
  bool _isCompleting = false;

  int get currentPage => _currentPage;

  int get pageCount => pages.length;

  bool get isLastPage => _currentPage >= pageCount - 1;

  bool get isCompleting => _isCompleting;

  OnboardingPageData get currentPageData => pages[_currentPage];

  void onPageChanged(int index) {
    if (_currentPage == index) return;
    _currentPage = index;
    notifyListeners();
  }

  void nextPage(PageController controller) {
    if (isLastPage) return;
    controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  Future<void> completeOnboarding() async {
    if (_isCompleting) return;
    _isCompleting = true;
    notifyListeners();
    try {
      await OnboardingService.markCompleted();
    } finally {
      _isCompleting = false;
      notifyListeners();
    }
  }
}
