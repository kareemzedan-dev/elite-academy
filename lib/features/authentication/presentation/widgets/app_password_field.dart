import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.hintText,
    this.validator,
    this.textInputAction,
    this.onChanged,
    this.showRequiredAsterisk = true,
  });

  final TextEditingController controller;
  final String? hintText;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool showRequiredAsterisk;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    // Arabic reference: lock on the start side (right), eye on the end side (left).
    // LTR mirrors positions via Directionality — glyphs themselves are not flipped.
    return AppTextField(
      controller: widget.controller,
      hintText: widget.hintText,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      obscureText: _obscure,
      showRequiredAsterisk: widget.showRequiredAsterisk,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: const [AutofillHints.password],
      prefixIcon: Padding(
        padding: EdgeInsetsDirectional.only(start: AppSizes.p4),
        child: AppAssetIcon.field(
          AssetsManager.passwordIcon,
          color: colors.onSurface,
        ),
      ),
      suffixIcon: IconButton(
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: _obscure
            ? AppAssetIcon.action(
                AssetsManager.hidePasswordIcon,
                color: colors.subtitle,
              )
            // No "show password" asset provided — keep Material only for this state.
            : AppIcon(
                Icons.visibility_outlined,
                color: colors.subtitle,
                size: AppSizes.iconAction,
              ),
      ),
    );
  }
}
