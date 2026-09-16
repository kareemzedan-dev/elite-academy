import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/core/widgets/vertically_centered_scroll_view.dart';
import 'package:elite_academy/features/onboarding/presentation/cubits/onboarding_cubit.dart';
import 'package:elite_academy/features/onboarding/presentation/cubits/onboarding_state.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_actions.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_page.dart';

class OnboardingBody extends StatefulWidget {
  const OnboardingBody({
    super.key,
    required this.headerHeight,
    this.onFinished,
  });

  final double headerHeight;
  final VoidCallback? onFinished;

  @override
  State<OnboardingBody> createState() => _OnboardingBodyState();
}

class _OnboardingBodyState extends State<OnboardingBody> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish(OnboardingCubit cubit) async {
    await cubit.completeOnboarding();
    if (!mounted) return;
    widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    // Align content with the white sheet top (headerHeight), keeping overlap subtle.
    final sheetTopInset = widget.headerHeight;

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        return Stack(
          children: [
            Column(
              children: [
                SizedBox(height: sheetTopInset),
                SizedBox(height: AppSizes.h12),
                const SheetDragHandle(),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: state.pageCount,
                    onPageChanged: cubit.onPageChanged,
                    itemBuilder: (context, index) {
                      return VerticallyCenteredScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: OnboardingPage(
                          page: state.pages[index],
                          pageCount: state.pageCount,
                          currentIndex: state.currentPage,
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: AppSizes.h24),
                SafeArea(
                  top: false,
                  child: OnboardingActions(
                    isLoading: state.isCompleting,
                    onSkip: () => _finish(cubit),
                    onContinue: () {
                      if (state.isLastPage) {
                        _finish(cubit);
                      } else {
                        cubit.nextPage(_pageController);
                      }
                    },
                  ),
                ),
                SizedBox(height: AppSizes.h16),
              ],
            ),
            if (state.currentPage > 0)
              OnboardingBackButton(
                onPressed: () => cubit.previousPage(_pageController),
              ),
          ],
        );
      },
    );
  }
}
