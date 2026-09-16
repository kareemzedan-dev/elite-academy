import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/services/onboarding_service.dart';
import 'package:elite_academy/features/onboarding/domain/entities/onboarding_page_data.dart';
import 'package:elite_academy/features/onboarding/presentation/cubits/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    int initialPage = 0,
    List<OnboardingPageData>? pages,
  }) : super(
          OnboardingState(
            currentPage: initialPage,
            pages: pages ?? OnboardingPageData.pages,
          ),
        );

  void onPageChanged(int index) {
    if (state.currentPage == index) return;
    emit(state.copyWith(currentPage: index));
  }

  void nextPage(PageController controller) {
    if (state.isLastPage) return;
    controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  void previousPage(PageController controller) {
    if (state.currentPage <= 0) return;
    controller.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  Future<void> completeOnboarding() async {
    if (state.isCompleting) return;
    emit(state.copyWith(isCompleting: true));
    try {
      await OnboardingService.markCompleted();
    } finally {
      emit(state.copyWith(isCompleting: false));
    }
  }
}
