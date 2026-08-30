import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/services/locale_service.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';
import 'package:elite_academy/features/language/presentation/cubits/select_language_state.dart';

class SelectLanguageCubit extends Cubit<SelectLanguageState> {
  SelectLanguageCubit({AppLanguage? initialLanguage})
      : super(
          SelectLanguageState(
            selectedLanguage: initialLanguage ?? AppLanguage.arabic,
          ),
        );

  /// Applies locale + direction immediately and persists the choice.
  Future<void> selectLanguage(
    BuildContext context,
    AppLanguage language,
  ) async {
    if (state.selectedLanguage == language &&
        context.locale.languageCode == language.code) {
      return;
    }

    emit(state.copyWith(selectedLanguage: language));

    final locale = Locale(language.code);
    await context.setLocale(locale);
    await LocaleService.saveLocale(locale);
  }

  /// Continues onboarding only — language is already active from selection.
  /// Persists the current selection so startup treats language as confirmed
  /// even if the user never changed the default option.
  Future<void> continuePressed() async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));

    try {
      await LocaleService.saveLocale(Locale(state.selectedLanguage.code));
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false));
      }
    }
  }
}
