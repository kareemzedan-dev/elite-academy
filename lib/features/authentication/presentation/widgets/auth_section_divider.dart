import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class AuthSectionDivider extends StatelessWidget {
  const AuthSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Expanded(
          child: Divider(color: colors.divider, thickness: AppSizes.w(1)),
        ),
        Container(
          width: AppSizes.w(8),
          height: AppSizes.w(8),
          margin: EdgeInsets.symmetric(horizontal: AppSizes.p8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.divider, width: AppSizes.w(1.2)),
            color: colors.sheet,
          ),
        ),
        Expanded(
          child: Divider(color: colors.divider, thickness: AppSizes.w(1)),
        ),
      ],
    );
  }
}
