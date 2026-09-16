import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';

/// Shown when instructor chat is blocked until the student enrolls.
class ChatInstructorGatedState extends StatelessWidget {
  const ChatInstructorGatedState({
    super.key,
    required this.onEnroll,
    required this.onBack,
  });

  final VoidCallback onEnroll;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p28,
          vertical: AppSizes.h24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppSizes.w(360)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AssetsManager.chatEmptyIllustration,
                width: AppSizes.w(168),
                fit: BoxFit.contain,
                matchTextDirection: false,
              ),
              SizedBox(height: AppSizes.h20),
              Text(
                'chat_instructor_gated_title'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.titleBold(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp18,
                ),
              ),
              SizedBox(height: AppSizes.h10),
              Text(
                'chat_instructor_gated_body'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                  fontSize: AppSizes.sp14,
                  height: 1.55,
                ),
              ),
              SizedBox(height: AppSizes.h28),
              PrimaryButton(
                label: 'chat_instructor_gated_cta'.tr(),
                onPressed: onEnroll,
              ),
              SizedBox(height: AppSizes.h10),
              SecondaryButton(
                label: 'chat_instructor_gated_back'.tr(),
                onPressed: onBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
