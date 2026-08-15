import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.height,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      width: double.infinity,
      height: height ?? AppSizes.h56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          backgroundColor: colors.sheet,
          side: BorderSide(color: colors.divider, width: AppSizes.w(1.2)),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
          ),
          padding: EdgeInsets.symmetric(horizontal: AppSizes.p12),
        ),
        child: child ??
            Text(
              label!,
              style: StylesManager.buttonLabel(colors.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      ),
    );
  }
}
