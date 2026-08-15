import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_view.dart';
import 'package:elite_academy/features/support/domain/support_demo_data.dart';
import 'package:elite_academy/features/support/presentation/widgets/contact_channel_card.dart';
import 'package:elite_academy/features/support/presentation/widgets/support_info_banner.dart';

class ContactUsView extends StatelessWidget {
  const ContactUsView({super.key});

  static const String routeName = '/contact-us';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final channels = SupportDemoData.channels;

    return FeatureSheetScaffold(
      title: 'contact_title'.tr(),
      backStyle: FeatureBackStyle.navy,
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        children: [
          SupportInfoBanner(
            text: 'contact_banner_title'.tr(),
            subtitle: 'contact_banner_subtitle'.tr(),
            illustrationAsset: AssetsManager.contactIllustration,
            illustrationAtStart: true,
          ),
          SizedBox(height: AppSizes.h16),
          for (var i = 0; i < channels.length; i++) ...[
            ContactChannelCard(
              channel: channels[i],
              onTap: () {
                if (i == 1) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChatView(),
                    ),
                  );
                }
              },
            ),
            SizedBox(height: AppSizes.h12),
          ],
          // Capture ambient direction before forcing LTR for icon placement.
          Builder(
            builder: (context) {
              final ambientDirection = Directionality.of(context);
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSizes.p16),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? colors.tileSelectedBackground
                      : ColorsManager.otpActiveFill,
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                ),
                // Visual left: gold clock circle; visual right: hours text.
                child: Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Row(
                    children: [
                      Container(
                        width: AppSizes.w(40),
                        height: AppSizes.w(40),
                        decoration: const BoxDecoration(
                          color: ColorsManager.otpActiveBorder,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: AppAssetIcon(
                          AssetsManager.clockIcon,
                          size: AppSizes.iconAction,
                          color: ColorsManager.white,
                        ),
                      ),
                      SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Directionality(
                          textDirection: ambientDirection,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'contact_working_hours'.tr(),
                                style: StylesManager.subtitleRegular(
                                  colors.subtitle,
                                ).copyWith(fontSize: AppSizes.sp12),
                              ),
                              SizedBox(height: AppSizes.h4),
                              Text(
                                'contact_working_hours_value'.tr(),
                                style: StylesManager.languageLabel(
                                  ColorsManager.otpActiveBorder,
                                ).copyWith(
                                  fontSize: AppSizes.sp14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
