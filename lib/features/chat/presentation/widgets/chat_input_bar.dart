import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final actionBg =
        isDark ? colors.surface : const Color(0xFFF0F0F0);
    final actionIcon = isDark ? colors.onSurface : const Color(0xFF5A5A5A);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          bottom: AppSizes.h12,
          top: AppSizes.h8,
        ),
        // Lock physical order to match reference: send | field | attach | mic.
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Row(
            children: [
              _CircleAction(
                background: ColorsManager.primary,
                onTap: onSend,
                child: AppAssetIcon(
                  AssetsManager.sendIcon,
                  size: AppSizes.iconAction,
                  color: ColorsManager.white,
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: Container(
                  height: AppSizes.h(48),
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  decoration: BoxDecoration(
                    color: isDark ? colors.surface : ColorsManager.white,
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                    border: Border.all(
                      color: isDark
                          ? colors.tileBorder
                          : ColorsManager.stroke,                    ),
                  ),
                  alignment: Alignment.center,
                  child: Directionality(
                    textDirection: Directionality.of(context),
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      style: StylesManager.subtitleRegular(colors.onSurface)
                          .copyWith(fontSize: AppSizes.sp14),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'chat_input_hint'.tr(),
                        hintStyle:
                            StylesManager.subtitleRegular(colors.subtitle)
                                .copyWith(fontSize: AppSizes.sp14),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSizes.p8),
              _CircleAction(
                background: actionBg,
                onTap: () {},
                child: AppAssetIcon(
                  AssetsManager.attachmentIcon,
                  size: AppSizes.iconAction,
                  color: actionIcon,
                ),
              ),
              SizedBox(width: AppSizes.p8),
              _CircleAction(
                background: actionBg,
                onTap: () {},
                child: AppAssetIcon(
                  AssetsManager.micIcon,
                  size: AppSizes.iconAction,
                  color: actionIcon,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.background,
    required this.onTap,
    required this.child,
  });

  final Color background;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.w(44),
          height: AppSizes.w(44),
          child: Center(child: child),
        ),
      ),
    );
  }
}
