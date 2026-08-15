import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints,
    this.showRequiredAsterisk = false,
    this.useFloatingLabel = false,
  });

  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool showRequiredAsterisk;
  final bool useFloatingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? ColorsManager.fieldFillDark : ColorsManager.fieldFill;
    final baseHint = hintText ?? labelText;

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      onChanged: onChanged,
      onTap: onTap,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      style: StylesManager.languageLabel(colors.onSurface).copyWith(
        fontWeight: FontWeight.w500,
        fontSize: AppSizes.sp14,
      ),
      decoration: InputDecoration(
        hintText: (showRequiredAsterisk || useFloatingLabel) ? null : baseHint,
        hintStyle: StylesManager.subtitleRegular(colors.subtitle),
        label: baseHint == null || !(showRequiredAsterisk || useFloatingLabel)
            ? null
            : Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: baseHint,
                      style: StylesManager.subtitleRegular(colors.subtitle),
                    ),
                    if (showRequiredAsterisk)
                      TextSpan(
                        text: ' *',
                        style: StylesManager.subtitleRegular(
                          ColorsManager.error,
                        ),
                      ),
                  ],
                ),
              ),
        floatingLabelBehavior: useFloatingLabel
            ? FloatingLabelBehavior.always
            : FloatingLabelBehavior.never,
        filled: true,
        fillColor: fill,
        counterText: '',
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
          vertical: AppSizes.p16,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        enabledBorder: _border(colors.divider),
        focusedBorder: _border(colors.buttonBackground),
        errorBorder: _border(ColorsManager.error),
        focusedErrorBorder: _border(ColorsManager.error),
        disabledBorder: _border(colors.divider),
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
