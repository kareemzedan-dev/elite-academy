import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_referral_usecase.dart';
import 'package:elite_academy/features/profile/presentation/cubits/referral_cubit.dart';

class ReferralView extends StatelessWidget {
  const ReferralView({super.key});

  static const String routeName = '/referral';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReferralCubit(
        getReferralUseCase: context.read<GetReferralUseCase>(),
      )..load(),
      child: const _ReferralBody(),
    );
  }
}

class _ReferralBody extends StatelessWidget {
  const _ReferralBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return BlocBuilder<ReferralCubit, ReferralState>(
      builder: (context, state) {
        final cubit = context.read<ReferralCubit>();
        final code = state.code;

        if (state.isLoading) {
          return FeatureSheetScaffold(
            title: 'referral_title'.tr(),
            backStyle: FeatureBackStyle.navy,
            body: const ReferralPageShimmer(),
          );
        }

        if (state.failure != null) {
          return FeatureSheetScaffold(
            title: 'referral_title'.tr(),
            backStyle: FeatureBackStyle.navy,
            body: AppPullRefresh.fill(
              onRefresh: cubit.refresh,
              child: Center(
              child: TextButton.icon(
                onPressed: cubit.load,
                icon: const Icon(Icons.refresh),
                label: Text(failureMessage(state.failure!)),
              ),
              ),
            ),
          );
        }

        return FeatureSheetScaffold(
          title: 'referral_title'.tr(),
          backStyle: FeatureBackStyle.navy,
          footer: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p20,
                end: AppSizes.p20,
                bottom: AppSizes.h16,
                top: AppSizes.h8,
              ),
              child: PrimaryButton(
                label: 'certificate_share'.tr(),
                onPressed: cubit.shareCode,
                leading: isRtl
                    ? null
                    : AppAssetIcon(
                        AssetsManager.shareNodesIcon,
                        size: AppSizes.sp18,
                        color: colors.buttonForeground,
                      ),
                trailing: isRtl
                    ? AppAssetIcon(
                        AssetsManager.shareNodesIcon,
                        size: AppSizes.sp18,
                        color: colors.buttonForeground,
                      )
                    : null,
              ),
            ),
          ),
          body: AppPullRefresh(
            onRefresh: cubit.refresh,
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p20,
              end: AppSizes.p20,
              top: AppSizes.h16,
              bottom: AppSizes.h16,
            ),
            children: [
              Image.asset(
                AssetsManager.referralIllustration,
                height: AppSizes.h(180),
                fit: BoxFit.contain,
                matchTextDirection: false,
              ),
              SizedBox(height: AppSizes.h20),
              Text(
                'referral_headline'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.titleBold(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp18,
                ),
              ),
              SizedBox(height: AppSizes.h10),
              Text(
                'referral_body'.tr(),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                  fontSize: AppSizes.sp13,
                  height: 1.55,
                ),
              ),
              SizedBox(height: AppSizes.h24),
              Container(
                padding: EdgeInsets.all(AppSizes.p8),
                decoration: BoxDecoration(
                  color: isDark ? colors.surface : ColorsManager.lightGray,
                  borderRadius: BorderRadius.circular(AppSizes.r16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding:
                            EdgeInsetsDirectional.only(start: AppSizes.p12),
                        child: Text(
                          code,
                          style: StylesManager.languageLabel(colors.onSurface)
                              .copyWith(
                            fontSize: AppSizes.sp16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: colors.buttonBackground,
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                      child: InkWell(
                        onTap: () async {
                          await cubit.copyCode(code);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('order_summary_copied'.tr()),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(AppSizes.r12),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.p14,
                            vertical: AppSizes.p10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppAssetIcon(
                                AssetsManager.copyIcon,
                                size: AppSizes.sp16,
                                color: colors.buttonForeground,
                              ),
                              SizedBox(width: AppSizes.p6),
                              Text(
                                'referral_copy'.tr(),
                                style: StylesManager.buttonLabel(
                                  colors.buttonForeground,
                                ).copyWith(fontSize: AppSizes.sp13),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSizes.h16),
              Text(
                'referral_success_count'
                    .tr(args: ['${state.successfulInvites}']),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(
                  ColorsManager.otpActiveBorder,
                ).copyWith(
                  fontSize: AppSizes.sp14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
