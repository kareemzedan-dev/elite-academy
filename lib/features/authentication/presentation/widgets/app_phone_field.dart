import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/authentication/domain/entities/phone_country.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/phone_country_flag.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/phone_country_picker_sheet.dart';

class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    super.key,
    required this.controller,
    required this.hintText,
    this.validator,
    this.countryCode = '+962',
    this.maxLength = 15,
    this.isOptional = false,
    this.onChanged,
    this.onCountryChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final String? Function(String?)? validator;
  final String countryCode;
  final int maxLength;
  final bool isOptional;
  final ValueChanged<String>? onChanged;
  final ValueChanged<PhoneCountry>? onCountryChanged;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  late PhoneCountry _country;

  @override
  void initState() {
    super.initState();
    _country = PhoneCountry.fromDialCode(widget.countryCode);
  }

  @override
  void didUpdateWidget(covariant AppPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      _country = PhoneCountry.fromDialCode(widget.countryCode);
    }
  }

  Future<void> _pickCountry() async {
    FocusScope.of(context).unfocus();
    final selected = await PhoneCountryPickerSheet.show(
      context,
      selected: _country,
    );
    if (selected == null || !mounted) return;
    setState(() => _country = selected);
    widget.onCountryChanged?.call(selected);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? ColorsManager.fieldFillDark : ColorsManager.fieldFill;
    final hint = widget.isOptional
        ? '${widget.hintText} (${'field_optional'.tr()})'
        : widget.hintText;

    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      onChanged: widget.onChanged,
      maxLength: widget.maxLength,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: StylesManager.languageLabel(colors.onSurface).copyWith(
        fontWeight: FontWeight.w500,
        fontSize: AppSizes.sp14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: StylesManager.subtitleRegular(colors.subtitle),
        counterText: '',
        filled: true,
        fillColor: fill,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.p12,
          vertical: AppSizes.p14,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefixIcon: Padding(
          padding: EdgeInsetsDirectional.only(start: AppSizes.p8),
          child: Material(
            color: ColorsManager.transparent,
            child: InkWell(
              onTap: _pickCountry,
              borderRadius: BorderRadius.circular(AppSizes.rFull),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSizes.p6,
                  vertical: AppSizes.p8,
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PhoneCountryFlag(country: _country, size: AppSizes.w20),
                      SizedBox(width: AppSizes.p6),
                      Text(
                        _country.dialCode,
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
                    ],
                  ),
                ),
              ),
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
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.controller,
                  builder: (context, value, _) {
                    return Text(
                      '${value.text.length}/${widget.maxLength}',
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
