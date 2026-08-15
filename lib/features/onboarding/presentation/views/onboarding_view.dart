import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/onboarding/presentation/view_models/onboarding_view_model.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_body.dart';
import 'package:elite_academy/features/onboarding/presentation/widgets/onboarding_page.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({
    super.key,
    this.onFinished,
  });

  static const String routeName = '/onboarding';

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    // Navy header stays behind the fixed back button; white sheet starts below it.
    final headerHeight = (AppSizes.screenHeight * 0.2).clamp(
      AppSizes.h(72),
      AppSizes.h(120),
    );

    return ChangeNotifierProvider(
      create: (_) => OnboardingViewModel(),
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        body: Stack(
          children: [
            Positioned(
              top: headerHeight,
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.sheet,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.r32),
                  ),
                ),
              ),
            ),
            OnboardingBody(
              headerHeight: headerHeight,
              onFinished: onFinished,
            ),
            OnboardingBackButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
