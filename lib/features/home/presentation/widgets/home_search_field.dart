import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

class HomeSearchField extends StatelessWidget {
  const HomeSearchField({
    super.key,
    this.onChanged,
    this.onTap,
    this.controller,
    this.readOnly = false,
    this.autofocus = false,
  });

  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final bool readOnly;
  final bool autofocus;

  static const Color _hintGold = Color(0xFF907A4F);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? ColorsManager.fieldFillDark : const Color(0xFFF7F7F8);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: readOnly,
      autofocus: autofocus,
      style: StylesManager.subtitleRegular(colors.onSurface),
      decoration: InputDecoration(
        hintText: 'home_search_hint'.tr(),
        hintStyle: StylesManager.subtitleRegular(_hintGold).copyWith(
          fontSize: AppSizes.sp14,
        ),
        filled: true,
        fillColor: fill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.p14,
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
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          borderSide: BorderSide(color: colors.divider.withValues(alpha: 0.8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          borderSide: const BorderSide(color: _hintGold),
        ),
      ),
    );
  }
}
