import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

/// Email + edit control matching the OTP reference (edit left of email).
class EmailEditChip extends StatelessWidget {
  const EmailEditChip({
    super.key,
    required this.email,
    this.onEdit,
  });

  final String email;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEdit,
              child: AppAssetIcon.chip(
                AssetsManager.editIcon,
              ),
            ),
          ),
          SizedBox(width: AppSizes.p10),
          Flexible(
            child: Text(
              email,
              textAlign: TextAlign.start,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontWeight: FontWeight.w700,
                fontSize: AppSizes.sp14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
