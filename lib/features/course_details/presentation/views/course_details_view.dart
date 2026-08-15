import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/course_details/presentation/view_models/course_details_view_model.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_about_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_content_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_info_widgets.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_reviews_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_segmented_tabs.dart';

class CourseDetailsView extends StatelessWidget {
  const CourseDetailsView({super.key, this.data});

  static const String routeName = '/course-details';

  final CourseDetailsData? data;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CourseDetailsViewModel(data: data),
      child: const _CourseDetailsBody(),
    );
  }
}

class _CourseDetailsBody extends StatelessWidget {
  const _CourseDetailsBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CourseDetailsViewModel>();
    final data = vm.data;
    final colors = context.appColors;

    return FeatureSheetScaffold(
      title: context.tr('course_details_page_title'),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            bottom: AppSizes.h12,
            top: AppSizes.h8,
          ),
          child: PrimaryButton(
            label: context.tr('course_details_subscribe'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => OrderSummaryView(
                    data: OrderSummaryData.fromCourse(data),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h8,
        ),
        children: [
          _CourseHeroImage(
            imageAsset: data.imageAsset,
            isFavorite: vm.isFavorite,
            onFavorite: vm.toggleFavorite,
          ),
          SizedBox(height: AppSizes.h14),
          Text(
            context.tr(data.titleKey),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp18,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          SizedBox(height: AppSizes.h10),
          Row(
            children: [
              CoursePriceRow(price: data.price),
              const Spacer(),
              AppAssetIcon(
                AssetsManager.starIcon,
                size: AppSizes.sp14,
                color: ColorsManager.accent,
              ),
              SizedBox(width: AppSizes.p4),
              Text(
                '${data.rating.toStringAsFixed(1)} / ${data.reviewsScore.toStringAsFixed(1)}',
                style: StylesManager.subtitleRegular(colors.subtitle)
                    .copyWith(fontSize: AppSizes.sp12),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h14),
          InstructorCard(
            nameKey: data.instructorNameKey,
            titleKey: data.instructorTitleKey,
            avatarAsset: data.instructorAvatar,
          ),
          SizedBox(height: AppSizes.h16),
          CourseSegmentedTabs(
            selected: vm.tab,
            onChanged: vm.selectTab,
          ),
          SizedBox(height: AppSizes.h14),
          switch (vm.tab) {
            CourseDetailsTab.about => CourseAboutTab(data: data),
            CourseDetailsTab.content => CourseContentTab(
                sections: data.sections,
                isExpanded: vm.isSectionExpanded,
                onToggle: vm.toggleSection,
              ),
            CourseDetailsTab.reviews => CourseReviewsTab(data: data),
          },
        ],
      ),
    );
  }
}

class _CourseHeroImage extends StatelessWidget {
  const _CourseHeroImage({
    required this.imageAsset,
    required this.isFavorite,
    required this.onFavorite,
  });

  final String imageAsset;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              matchTextDirection: false,
            ),
            // Reference: share + heart on the physical top-left.
            Positioned(
              top: AppSizes.p10,
              left: AppSizes.p10,
              child: Row(
                children: [
                  _CircleAction(
                    asset: AssetsManager.shareIcon,
                    onTap: () {},
                  ),
                  SizedBox(width: AppSizes.p8),
                  _CircleAction(
                    asset: AssetsManager.heartIcon,
                    color: isFavorite
                        ? ColorsManager.error
                        : const Color(0xFF898A8A),
                    onTap: onFavorite,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.asset,
    required this.onTap,
    this.color,
  });

  final String asset;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsManager.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.w(34),
          height: AppSizes.w(34),
          child: Center(
            child: AppAssetIcon(
              asset,
              size: AppSizes.iconField,
              color: color ?? const Color(0xFF898A8A),
            ),
          ),
        ),
      ),
    );
  }
}
