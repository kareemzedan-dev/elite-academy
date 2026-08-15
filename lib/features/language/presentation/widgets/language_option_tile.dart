import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/language/presentation/widgets/language_radio_indicator.dart';

class LanguageOptionTile extends StatelessWidget {
  const LanguageOptionTile({
    super.key,
    required this.label,
    required this.flagAsset,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String flagAsset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.sheet,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          constraints: BoxConstraints(minHeight: AppSizes.h64),
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p12,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.tileSelectedBackground
                : colors.tileBackground,
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: Border.all(
              color: isSelected
                  ? colors.tileSelectedBorder
                  : colors.tileBorder,
              width: isSelected ? AppSizes.w(1.5) : AppSizes.w(1),
            ),
          ),
          child: Row(
            children: [
              ClipOval(
                child: SvgPicture.asset(
                  flagAsset,
                  width: AppSizes.w32,
                  height: AppSizes.w32,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: AppSizes.p12),
              Expanded(
                child: Text(
                  label,
                  style: StylesManager.languageLabel(colors.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: AppSizes.p12),
              LanguageRadioIndicator(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}
