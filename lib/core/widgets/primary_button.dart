import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.showForwardIcon = false,
    this.leading,
    this.trailing,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool showForwardIcon;
  final Widget? leading;
  final Widget? trailing;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final buttonHeight = height ?? AppSizes.h56;
    final isCompact = height != null && height! < AppSizes.h56;

    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.buttonBackground,
          foregroundColor: colors.buttonForeground,
          disabledBackgroundColor:
              colors.buttonBackground.withValues(alpha: 0.6),
          elevation: 0,
          shadowColor: colors.buttonBackground.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? AppSizes.p12 : AppSizes.p24,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: AppSizes.w24,
                height: AppSizes.w24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.buttonForeground,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[
                    leading!,
                    SizedBox(width: AppSizes.p8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: StylesManager.buttonLabel(colors.buttonForeground)
                          .copyWith(
                        fontSize: isCompact ? AppSizes.sp13 : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (showForwardIcon) ...[
                    SizedBox(width: AppSizes.p6),
                    AppForwardIcon(
                      size: isCompact ? AppSizes.sp16 : AppSizes.sp20,
                      color: colors.buttonForeground,
                    ),
                  ] else if (trailing != null) ...[
                    SizedBox(width: AppSizes.p8),
                    trailing!,
                  ],
                ],
              ),
      ),
    );
  }
}
