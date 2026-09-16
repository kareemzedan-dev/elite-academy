import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/support/domain/entities/support_models.dart';
import 'package:elite_academy/features/support/domain/usecases/get_contact_settings_usecase.dart';
import 'package:elite_academy/features/support/presentation/cubits/contact_us_cubit.dart';
import 'package:elite_academy/features/support/presentation/widgets/contact_channel_card.dart';
import 'package:elite_academy/features/support/presentation/widgets/support_info_banner.dart';

class ContactUsView extends StatelessWidget {
  const ContactUsView({super.key});

  static const String routeName = '/contact-us';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ContactUsCubit(
        getContactSettingsUseCase: context.read<GetContactSettingsUseCase>(),
      )..load(),
      child: const _ContactUsBody(),
    );
  }
}

class _ContactUsBody extends StatelessWidget {
  const _ContactUsBody();

  Future<void> _openChannel(
    BuildContext context,
    ContactChannel channel,
  ) async {
    final uri = channel.uri;
    if (uri == null) {
      await showErrorPopup(context, 'error_unknown');
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      await showErrorPopup(context, 'error_unknown');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocBuilder<ContactUsCubit, ContactUsState>(
      builder: (context, state) {
        final hours = state.workingHours?.trim() ?? '';

        return FeatureSheetScaffold(
          title: 'contact_title'.tr(),
          backStyle: FeatureBackStyle.navy,
          onBack: () => Navigator.of(context).maybePop(),
          body: state.isLoading
              ? const ContactUsShimmer()
              : state.hasError
              ? AppPullRefresh.fill(
                  onRefresh: () => context.read<ContactUsCubit>().refresh(),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSizes.p24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            failureMessage(state.failure!),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: AppSizes.h12),
                          TextButton(
                            onPressed: () =>
                                context.read<ContactUsCubit>().load(),
                            child: Text('error_retry'.tr()),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : AppPullRefresh(
                  onRefresh: () => context.read<ContactUsCubit>().refresh(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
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
                      for (var i = 0; i < state.channels.length; i++) ...[
                        ContactChannelCard(
                          channel: state.channels[i],
                          onTap: () => _openChannel(context, state.channels[i]),
                        ),
                        SizedBox(height: AppSizes.h12),
                      ],
                      if (hours.isNotEmpty)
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
                                borderRadius: BorderRadius.circular(
                                  AppSizes.rFull,
                                ),
                              ),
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'contact_working_hours'.tr(),
                                              style:
                                                  StylesManager.subtitleRegular(
                                                    colors.subtitle,
                                                  ).copyWith(
                                                    fontSize: AppSizes.sp12,
                                                  ),
                                            ),
                                            SizedBox(height: AppSizes.h4),
                                            Text(
                                              context.displayText(hours),
                                              style:
                                                  StylesManager.languageLabel(
                                                    ColorsManager
                                                        .otpActiveBorder,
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
                ),
        );
      },
    );
  }
}
