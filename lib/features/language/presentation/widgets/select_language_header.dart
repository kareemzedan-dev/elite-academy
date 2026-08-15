import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/language/presentation/widgets/language_logo.dart';

class SelectLanguageHeader extends StatelessWidget {
  const SelectLanguageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highlight = 'choose_language_highlight'.tr();

    return Column(
      children: [
        const LanguageLogo(),
        SizedBox(height: AppSizes.h24),
        Text.rich(
          TextSpan(
            style: StylesManager.titleBold(colors.onSurface),
            children: _buildTitleSpans(
              template: 'choose_language_title'.tr(args: [highlight]),
              highlight: highlight,
              highlightStyle: StylesManager.titleBold(colors.accent),
            ),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSizes.h12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.p8),
          child: Text(
            'choose_language_subtitle'.tr(),
            style: StylesManager.subtitleRegular(colors.subtitle),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  List<InlineSpan> _buildTitleSpans({
    required String template,
    required String highlight,
    required TextStyle highlightStyle,
  }) {
    final index = template.indexOf(highlight);
    if (index < 0) {
      return [TextSpan(text: template)];
    }

    return [
      if (index > 0) TextSpan(text: template.substring(0, index)),
      TextSpan(text: highlight, style: highlightStyle),
      if (index + highlight.length < template.length)
        TextSpan(text: template.substring(index + highlight.length)),
    ];
  }
}
