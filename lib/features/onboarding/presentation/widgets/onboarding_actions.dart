import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';

class OnboardingActions extends StatelessWidget {
  const OnboardingActions({
    super.key,
    required this.onSkip,
    required this.onContinue,
    this.isLoading = false,
  });

  final VoidCallback onSkip;
  final VoidCallback onContinue;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    final skipButton = Expanded(
      flex: 2,
      child: SecondaryButton(
        label: 'skip_button'.tr(),
        onPressed: isLoading ? null : onSkip,
      ),
    );

    final continueButton = Expanded(
      flex: 3,
            child: PrimaryButton(
              label: 'continue_button'.tr(),
              isLoading: isLoading,
              showForwardIcon: true,
              onPressed: onContinue,
            ),
    );

    final gap = SizedBox(width: AppSizes.p12);

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.p24,
      ),
      child: Row(
        children: isRtl
            ? [continueButton, gap, skipButton]
            : [skipButton, gap, continueButton],
      ),
    );
  }
}
