import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/onboarding/domain/entities/onboarding_page_data.dart';

class OnboardingContent extends StatelessWidget {
  const OnboardingContent({
    super.key,
    required this.page,
  });

  final OnboardingPageData page;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highlight = page.highlightKey.tr();
    final titleTemplate = highlight.isEmpty
        ? page.titleKey.tr()
        : page.titleKey.tr(args: [highlight]);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.p8),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              style: StylesManager.titleBold(colors.onSurface),
              children: _buildTitleSpans(
                template: titleTemplate,
                highlight: highlight,
                highlightStyle: StylesManager.titleBold(colors.accent),
              ),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSizes.h12),
          Text(
            page.bodyKey.tr(),
            style: StylesManager.subtitleRegular(colors.subtitle),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _buildTitleSpans({
    required String template,
    required String highlight,
    required TextStyle highlightStyle,
  }) {
    if (highlight.isEmpty) {
      return [TextSpan(text: template)];
    }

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
