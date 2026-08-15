import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.w(40),
        height: AppSizes.h(4),
        decoration: BoxDecoration(
          color: context.appColors.handle,
          borderRadius: BorderRadius.circular(AppSizes.rFull),
        ),
      ),
    );
  }
}
