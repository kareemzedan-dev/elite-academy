import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/core/widgets/vertically_centered_scroll_view.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/language/presentation/cubits/select_language_cubit.dart';
import 'package:elite_academy/features/language/presentation/cubits/select_language_state.dart';
import 'package:elite_academy/features/language/presentation/widgets/language_option_tile.dart';
import 'package:elite_academy/features/language/presentation/widgets/select_language_header.dart';

class SelectLanguageBody extends StatelessWidget {
  const SelectLanguageBody({
    super.key,
    this.onContinueSuccess,
  });

  final VoidCallback? onContinueSuccess;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SelectLanguageCubit>();

    return BlocBuilder<SelectLanguageCubit, SelectLanguageState>(
      builder: (context, state) {
        return SafeArea(
          top: false,
          child: VerticallyCenteredScrollView(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p24,
              end: AppSizes.p24,
              top: AppSizes.p12,
              bottom: AppSizes.p24,
            ),
            top: const SheetDragHandle(),
            bottom: Padding(
              padding: EdgeInsets.only(top: AppSizes.h32),
              child: PrimaryButton(
                label: 'continue_button'.tr(),
                isLoading: state.isSubmitting,
                showForwardIcon: true,
                onPressed: () async {
                  await cubit.continuePressed();
                  if (!context.mounted) return;
                  onContinueSuccess?.call();
                },
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SelectLanguageHeader(),
                SizedBox(height: AppSizes.h32),
                LanguageOptionTile(
                  label: 'arabic_language'.tr(),
                  flagAsset: AssetsManager.flagJordan,
                  isSelected: state.isSelected(AppLanguage.arabic),
                  onTap: () => cubit.selectLanguage(
                    context,
                    AppLanguage.arabic,
                  ),
                ),
                SizedBox(height: AppSizes.h16),
                LanguageOptionTile(
                  label: 'english_language'.tr(),
                  flagAsset: AssetsManager.flagEnglish,
                  isSelected: state.isSelected(AppLanguage.english),
                  onTap: () => cubit.selectLanguage(
                    context,
                    AppLanguage.english,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
