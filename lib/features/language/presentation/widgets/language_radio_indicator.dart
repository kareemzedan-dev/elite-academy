import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class LanguageRadioIndicator extends StatelessWidget {
  const LanguageRadioIndicator({
    super.key,
    required this.isSelected,
  });

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final size = AppSizes.w24;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? colors.radioSelected : colors.radioUnselected,
          width: AppSizes.w(2),
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: AppSizes.w12,
                height: AppSizes.w12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.radioSelected,
                ),
              ),
            )
          : null,
    );
  }
}
