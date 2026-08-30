import 'package:equatable/equatable.dart';
import 'package:elite_academy/features/language/domain/entities/app_language.dart';

class SelectLanguageState extends Equatable {
  const SelectLanguageState({
    this.selectedLanguage = AppLanguage.arabic,
    this.isSubmitting = false,
  });

  final AppLanguage selectedLanguage;
  final bool isSubmitting;

  bool isSelected(AppLanguage language) => selectedLanguage == language;

  SelectLanguageState copyWith({
    AppLanguage? selectedLanguage,
    bool? isSubmitting,
  }) {
    return SelectLanguageState(
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [selectedLanguage, isSubmitting];
}
