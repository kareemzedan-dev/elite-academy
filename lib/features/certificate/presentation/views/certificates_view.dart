import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificates_usecase.dart';
import 'package:elite_academy/features/certificate/presentation/cubits/certificates_cubit.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_preview_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_verify_view.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/certificate_card.dart';

class CertificatesView extends StatelessWidget {
  const CertificatesView({super.key});

  static const String routeName = '/certificates';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CertificatesCubit(
        getCertificatesUseCase: context.read<GetCertificatesUseCase>(),
      )..load(),
      child: FeatureSheetScaffold(
        title: 'certificates_title'.tr(),
        backStyle: FeatureBackStyle.navy,
        trailing: IconButton(
          tooltip: 'certificate_verify_title'.tr(),
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CertificateVerifyView(),
              ),
            );
          },
          icon: AppIcon(
            Icons.verified_outlined,
            size: AppSizes.sp22,
            color: ColorsManager.white,
          ),
        ),
        body: BlocBuilder<CertificatesCubit, CertificatesState>(
          builder: (context, state) {
            return switch (state) {
              CertificatesLoading() => const CertificatesListShimmer(),
              CertificatesError(:final failure) => AppPullRefresh.fill(
                onRefresh: context.read<CertificatesCubit>().refresh,
                child: Center(
                  child: TextButton.icon(
                    onPressed: context.read<CertificatesCubit>().load,
                    icon: const Icon(Icons.refresh),
                    label: Text(failureMessage(failure)),
                  ),
                ),
              ),
              CertificatesLoaded(:final items) =>
                items.isEmpty
                    ? AppPullRefresh.fill(
                        onRefresh: context.read<CertificatesCubit>().refresh,
                        child: const _CertificatesEmptyState(),
                      )
                    : AppPullRefresh(
                        onRefresh: context.read<CertificatesCubit>().refresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsetsDirectional.only(
                            start: AppSizes.p16,
                            end: AppSizes.p16,
                            top: AppSizes.h20,
                            bottom: AppSizes.h24,
                          ),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(height: AppSizes.h12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return CertificateCard(
                              item: item,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        CertificatePreviewView(item: item),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
            };
          },
        ),
      ),
    );
  }
}

class _CertificatesEmptyState extends StatelessWidget {
  const _CertificatesEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('certificates_empty_title'),
              textAlign: TextAlign.center,
              style: StylesManager.languageLabel(
                colors.onSurface,
              ).copyWith(fontSize: AppSizes.sp16, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSizes.h8),
            Text(
              context.tr('certificates_empty_subtitle'),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(
                colors.subtitle,
              ).copyWith(fontSize: AppSizes.sp13, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
