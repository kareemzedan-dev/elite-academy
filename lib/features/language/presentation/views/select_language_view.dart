import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/language/presentation/view_models/select_language_view_model.dart';
import 'package:elite_academy/features/language/presentation/widgets/select_language_body.dart';

class SelectLanguageView extends StatelessWidget {
  const SelectLanguageView({
    super.key,
    this.onContinueSuccess,
  });

  final VoidCallback? onContinueSuccess;

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);

    return ChangeNotifierProvider(
      create: (_) => SelectLanguageViewModel(
        initialLanguage: AppLanguage.fromCode(context.locale.languageCode),
      ),
      child: Scaffold(
        backgroundColor: context.appColors.scaffoldBackground,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: AppSizes.screenHeight * 0.92,
              maxWidth: AppSizes.isMobile ? double.infinity : 520,
            ),
            decoration: BoxDecoration(
              color: context.appColors.sheet,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSizes.r32),
              ),
              boxShadow: [
                BoxShadow(
                  color: context.appColors.onSurface.withValues(alpha: 0.08),
                  blurRadius: AppSizes.w(24),
                  offset: Offset(0, -AppSizes.h(4)),
                ),
              ],
            ),
            child: SelectLanguageBody(
              onContinueSuccess: onContinueSuccess,
            ),
          ),
        ),
      ),
    );
  }
}
