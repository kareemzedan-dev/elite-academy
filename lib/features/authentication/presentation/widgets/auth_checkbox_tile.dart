import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

class AuthCheckboxTile extends StatelessWidget {
  const AuthCheckboxTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.labelWidget,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? labelWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Checkbox only — keeps tappable links in [labelWidget] working.
        InkWell(
          onTap: () => onChanged(!value),
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: AppSizes.w20,
            height: AppSizes.w20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: value ? colors.buttonBackground : colors.divider,
                width: AppSizes.w(1.5),
              ),
              color: value ? colors.buttonBackground : colors.sheet,
            ),
            child: value
                ? AppIcon(
                    Icons.check,
                    size: AppSizes.sp12,
                    color: colors.buttonForeground,
                  )
                : null,
          ),
        ),
        SizedBox(width: AppSizes.p8),
        Flexible(
          child: labelWidget ??
              GestureDetector(
                onTap: () => onChanged(!value),
                child: Text(
                  label,
                  style: StylesManager.subtitleRegular(colors.onSurface)
                      .copyWith(fontSize: AppSizes.sp13),
                ),
              ),
        ),
      ],
    );
  }
}
