import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/language/presentation/cubits/select_language_cubit.dart';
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
    final colors = context.appColors;
    final headerHeight = (AppSizes.screenHeight * 0.16).clamp(
      AppSizes.h(96),
      AppSizes.h(148),
    );

    return BlocProvider(
      create: (_) => SelectLanguageCubit(
        initialLanguage: AppLanguage.fromCode(context.locale.languageCode),
      ),
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        body: Column(
          children: [
            ColoredBox(
              color: colors.scaffoldBackground,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: headerHeight,
                  width: double.infinity,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  decoration: BoxDecoration(
                    color: colors.sheet,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.r32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.onSurface.withValues(alpha: 0.08),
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
          ],
        ),
      ),
    );
  }
}
