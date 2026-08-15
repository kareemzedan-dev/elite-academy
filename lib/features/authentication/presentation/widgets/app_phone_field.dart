import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    required this.controller,
    required this.hintText,
    this.validator,
    this.countryCode = '+962',
    this.maxLength = 10,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  final String countryCode;
  final int maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? ColorsManager.fieldFillDark : ColorsManager.fieldFill;

    // Placement uses Directionality (suffix = end/left in RTL).
    // Icon clusters use LTR so flag/code artwork order is never mirrored.
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: TextInputType.phone,
      onChanged: onChanged,
      maxLength: maxLength,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: StylesManager.languageLabel(colors.onSurface).copyWith(
        fontWeight: FontWeight.w500,
        fontSize: AppSizes.sp14,
      ),
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: fill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.p12,
          vertical: AppSizes.p14,
        ),
        prefixIcon: Padding(
          padding: EdgeInsetsDirectional.only(start: AppSizes.p8),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    return Text(
                      '${value.text.length}/$maxLength',
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp12),
                    );
                  },
                ),
                SizedBox(width: AppSizes.p8),
                AppAssetIcon.field(
                  AssetsManager.phoneIcon,
                  color: colors.onSurface,
                ),
              ],
            ),
          ),
        ),
        suffixIcon: Padding(
          padding: EdgeInsetsDirectional.only(end: AppSizes.p8),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AssetsManager.flagArabic,
                  width: AppSizes.w20,
                  height: AppSizes.w20,
                  matchTextDirection: false,
                ),
                SizedBox(width: AppSizes.p6),
                Text(
                  countryCode,
                  style: StylesManager.languageLabel(colors.onSurface)
                      .copyWith(fontSize: AppSizes.sp13),
                ),
                AppIcon(
                  Icons.keyboard_arrow_down,
                  color: colors.subtitle,
                  size: AppSizes.sp18,
                ),
                SizedBox(width: AppSizes.p6),
                Container(
                  width: AppSizes.w(1),
                  height: AppSizes.h20,
                  color: colors.divider,
                ),
                 Text.rich(
          TextSpan(
            
            children: [
                TextSpan(
                text: ' *',
                style: StylesManager.subtitleRegular(ColorsManager.error),
              ),
              TextSpan(
                text: hintText,
                style: StylesManager.subtitleRegular(colors.subtitle),
              ),
             
            ],
          ),
        ),
              ],
            ),
          ),
        ),
     
        floatingLabelBehavior: FloatingLabelBehavior.never,
        enabledBorder: _border(colors.divider),
        focusedBorder: _border(colors.buttonBackground),
        errorBorder: _border(ColorsManager.error),
        focusedErrorBorder: _border(ColorsManager.error),
      ),
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.rFull),
      borderSide: BorderSide(color: color, width: AppSizes.w(1)),
    );
  }
}
