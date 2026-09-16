import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/support/domain/usecases/get_faqs_usecase.dart';
import 'package:elite_academy/features/support/presentation/cubits/faqs_cubit.dart';
import 'package:elite_academy/features/support/presentation/widgets/faq_item_tile.dart';
import 'package:elite_academy/features/support/presentation/widgets/support_info_banner.dart';

class FaqsView extends StatelessWidget {
  const FaqsView({super.key});

  static const String routeName = '/faqs';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          FaqsCubit(getFaqsUseCase: context.read<GetFaqsUseCase>())..load(),
      child: const _FaqsBody(),
    );
  }
}

class _FaqsBody extends StatelessWidget {
  const _FaqsBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FaqsCubit>();

    return BlocBuilder<FaqsCubit, FaqsState>(
      builder: (context, state) {
        return FeatureSheetScaffold(
          title: 'faqs_title'.tr(),
          backStyle: FeatureBackStyle.navy,
          body: state.isLoading
              ? const FaqsListShimmer()
              : state.hasError
              ? AppPullRefresh.fill(
                  onRefresh: cubit.refresh,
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
                            onPressed: cubit.load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : AppPullRefresh(
                  onRefresh: cubit.refresh,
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
                        text: 'faqs_banner'.tr(),
                        illustrationAsset: AssetsManager.faqsIllustration,
                      ),
                      SizedBox(height: AppSizes.h16),
                      if (state.isEmpty)
                        Text(
                          'orders_empty_title'.tr(),
                          textAlign: TextAlign.center,
                        )
                      else
                        for (var i = 0; i < state.items.length; i++) ...[
                          FaqItemTile(
                            item: state.items[i],
                            expanded: state.expandedIndex == i,
                            onTap: () => cubit.toggle(i),
                          ),
                          if (i != state.items.length - 1)
                            SizedBox(height: AppSizes.h10),
                        ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}
