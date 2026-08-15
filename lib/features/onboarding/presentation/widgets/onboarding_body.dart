import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/features/onboarding/presentation/view_models/onboarding_view_model.dart';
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

  Future<void> _finish(OnboardingViewModel viewModel) async {
    await viewModel.completeOnboarding();
    if (!mounted) return;
    widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OnboardingViewModel>();
    // Align content with the white sheet top (headerHeight), keeping overlap subtle.
    final sheetTopInset = widget.headerHeight;

    return Column(
      children: [
        SizedBox(height: sheetTopInset),
        SizedBox(height: AppSizes.h12),
        const SheetDragHandle(),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: viewModel.pageCount,
            onPageChanged: viewModel.onPageChanged,
            itemBuilder: (context, index) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: OnboardingPage(
                        page: viewModel.pages[index],
                        pageCount: viewModel.pageCount,
                        currentIndex: viewModel.currentPage,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: AppSizes.h24),
        SafeArea(
          top: false,
          child: OnboardingActions(
            isLoading: viewModel.isCompleting,
            onSkip: () => _finish(viewModel),
            onContinue: () {
              if (viewModel.isLastPage) {
                _finish(viewModel);
              } else {
                viewModel.nextPage(_pageController);
              }
            },
          ),
        ),
        SizedBox(height: AppSizes.h16),
      ],
    );
  }
}
