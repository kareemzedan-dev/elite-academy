import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/support/presentation/view_models/faqs_view_model.dart';
import 'package:elite_academy/features/support/presentation/widgets/faq_item_tile.dart';
import 'package:elite_academy/features/support/presentation/widgets/support_info_banner.dart';

class FaqsView extends StatelessWidget {
  const FaqsView({super.key});

  static const String routeName = '/faqs';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FaqsViewModel(),
      child: const _FaqsBody(),
    );
  }
}

class _FaqsBody extends StatelessWidget {
  const _FaqsBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FaqsViewModel>();

    return FeatureSheetScaffold(
      title: 'faqs_title'.tr(),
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
            text: 'faqs_banner'.tr(),
            illustrationAsset: AssetsManager.faqsIllustration,
          ),
          SizedBox(height: AppSizes.h16),
          for (var i = 0; i < vm.items.length; i++) ...[
            FaqItemTile(
              item: vm.items[i],
              expanded: vm.expandedIndex == i,
              onTap: () => vm.toggle(i),
            ),
            if (i != vm.items.length - 1) SizedBox(height: AppSizes.h10),
          ],
        ],
      ),
    );
  }
}
