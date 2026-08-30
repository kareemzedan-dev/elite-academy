import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

class SearchSuggestionTile extends StatelessWidget {
  const SearchSuggestionTile({
    super.key,
    required this.labelKey,
    required this.query,
    required this.onTap,
    required this.onFill,
  });

  final String labelKey;
  final String query;
  final VoidCallback onTap;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final full = context.displayText(labelKey);
    final q = query.trim();

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.h14,
        ),
        child: Row(
          children: [
            AppAssetIcon(
              AssetsManager.searchIcon,
              size: AppSizes.iconField,
              color: colors.subtitle,
            ),
            SizedBox(width: AppSizes.p12),
            Expanded(
              child: _HighlightedSuggestion(
                fullText: full,
                query: q,
                matchStyle: StylesManager.languageLabel(colors.onSurface)
                    .copyWith(
                  fontSize: AppSizes.sp14,
                  fontWeight: FontWeight.w700,
                ),
                restStyle: StylesManager.subtitleRegular(colors.subtitle)
                    .copyWith(fontSize: AppSizes.sp14),
              ),
            ),
            InkWell(
              onTap: onFill,
              borderRadius: BorderRadius.circular(AppSizes.rFull),
              child: Padding(
                padding: EdgeInsets.all(AppSizes.p4),
                child: AppIcon(
                  Icons.north_west_rounded,
                  size: AppSizes.sp18,
                  color: colors.subtitle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedSuggestion extends StatelessWidget {
  const _HighlightedSuggestion({
    required this.fullText,
    required this.query,
    required this.matchStyle,
    required this.restStyle,
  });

  final String fullText;
  final String query;
  final TextStyle matchStyle;
  final TextStyle restStyle;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(fullText, style: restStyle);
    }

    final lowerFull = fullText.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerFull.indexOf(lowerQuery);

    if (index < 0) {
      return Text(fullText, style: restStyle);
    }

    final before = fullText.substring(0, index);
    final match = fullText.substring(index, index + query.length);
    final after = fullText.substring(index + query.length);

    return Text.rich(
      TextSpan(
        children: [
          if (before.isNotEmpty) TextSpan(text: before, style: restStyle),
          TextSpan(text: match, style: matchStyle),
          if (after.isNotEmpty) TextSpan(text: after, style: restStyle),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class SearchHeaderBar extends StatelessWidget {
  const SearchHeaderBar({
    super.key,
    required this.controller,
    required this.onCancel,
    required this.onClear,
  });

  final TextEditingController controller;
  final VoidCallback onCancel;
  final VoidCallback onClear;

  static const Color _hintGold = Color(0xFF907A4F);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? ColorsManager.fieldFillDark : const Color(0xFFF7F7F8);

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h8,
        bottom: AppSizes.h8,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              style: StylesManager.subtitleRegular(colors.onSurface),
              decoration: InputDecoration(
                hintText: 'home_search_hint'.tr(),
                hintStyle: StylesManager.subtitleRegular(_hintGold).copyWith(
                  fontSize: AppSizes.sp14,
                ),
                filled: true,
                fillColor: fill,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p12,
                ),
                prefixIcon: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSizes.p14,
                    end: AppSizes.p8,
                  ),
                  child: AppAssetIcon.field(
                    AssetsManager.searchIcon,
                    color: _hintGold,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: AppSizes.w(44),
                  minHeight: AppSizes.w(20),
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      onPressed: onClear,
                      icon: Container(
                        width: AppSizes.w(22),
                        height: AppSizes.w(22),
                        decoration: BoxDecoration(
                          color: colors.subtitle.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: AppIcon(
                          Icons.close_rounded,
                          size: AppSizes.sp14,
                          color: colors.subtitle,
                        ),
                      ),
                    );
                  },
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                  borderSide: const BorderSide(color: _hintGold),
                ),
              ),
            ),
          ),
          SizedBox(width: AppSizes.p8),
          Material(
            color: isDark ? colors.surface : ColorsManager.white,
            shape: StadiumBorder(
              side: BorderSide(color: colors.tileBorder),
            ),
            child: InkWell(
              onTap: onCancel,
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p14,
                  vertical: AppSizes.p10,
                ),
                child: Text(
                  context.tr('search_cancel'),
                  style: StylesManager.subtitleRegular(colors.onSurface)
                      .copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
