import 'package:equatable/equatable.dart';
import 'package:elite_academy/features/onboarding/domain/entities/onboarding_page_data.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.currentPage = 0,
    this.isCompleting = false,
    this.pages = OnboardingPageData.pages,
  });

  final int currentPage;
  final bool isCompleting;
  final List<OnboardingPageData> pages;

  int get pageCount => pages.length;

  bool get isLastPage => currentPage >= pageCount - 1;

  OnboardingPageData get currentPageData => pages[currentPage];

  OnboardingState copyWith({
    int? currentPage,
    bool? isCompleting,
    List<OnboardingPageData>? pages,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      isCompleting: isCompleting ?? this.isCompleting,
      pages: pages ?? this.pages,
    );
  }

  @override
  List<Object?> get props => [currentPage, isCompleting, pages];
}
