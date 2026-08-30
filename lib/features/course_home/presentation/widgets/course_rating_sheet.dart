import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/presentation/cubits/course_rating_cubit.dart';

class CourseRatingSheet extends StatelessWidget {
  const CourseRatingSheet({
    super.key,
    required this.data,
    required this.initialRating,
    required this.onSubmitted,
  });

  final CourseHomeData data;
  final double initialRating;
  final ValueChanged<double> onSubmitted;

  static Future<void> show(
    BuildContext context, {
    required CourseHomeData data,
    required double initialRating,
    required ValueChanged<double> onSubmitted,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (_) => CourseRatingSheet(
        data: data,
        initialRating: initialRating,
        onSubmitted: onSubmitted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CourseRatingCubit(
        initialRating: initialRating > 0 ? initialRating : 1,
      ),
      child: _CourseRatingBody(
        data: data,
        onSubmitted: onSubmitted,
      ),
    );
  }
}

class _CourseRatingBody extends StatelessWidget {
  const _CourseRatingBody({
    required this.data,
    required this.onSubmitted,
  });

  final CourseHomeData data;
  final ValueChanged<double> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<CourseRatingCubit>();
    final state = cubit.state;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        width: double.infinity,
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.p12,
          bottom: AppSizes.h20,
        ),
        decoration: BoxDecoration(
          color: colors.sheet,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.r32),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetDragHandle(),
                SizedBox(height: AppSizes.h16),
                _CourseSummaryCard(data: data),
                SizedBox(height: AppSizes.h20),
                Text(
                  context.tr('course_rating_title'),
                  textAlign: TextAlign.center,
                  style: StylesManager.titleBold(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp16,
                  ),
                ),
                SizedBox(height: AppSizes.h10),
                Text(
                  context.tr('course_rating_subtitle'),
                  textAlign: TextAlign.center,
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp12, height: 1.45),
                ),
                SizedBox(height: AppSizes.h16),
                Text(
                  context.tr('course_rating_choose'),
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: AppSizes.h12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starValue = index + 1.0;
                    final selected = state.rating >= starValue;
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p4),
                      child: InkWell(
                        onTap: () => cubit.setRating(starValue),
                        borderRadius: BorderRadius.circular(AppSizes.rFull),
                        child: AppAssetIcon(
                          AssetsManager.starIcon,
                          size: AppSizes.sp28,
                          color: selected
                              ? ColorsManager.accent
                              : colors.divider,
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: AppSizes.h16),
                TextField(
                  minLines: 3,
                  maxLines: 5,
                  onChanged: cubit.setComment,
                  style: StylesManager.subtitleRegular(colors.onSurface)
                      .copyWith(fontSize: AppSizes.sp13),
                  decoration: InputDecoration(
                    hintText: context.tr('course_rating_hint'),
                    hintStyle: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp13),
                    filled: true,
                    fillColor: context.isDarkMode
                        ? colors.surface
                        : ColorsManager.fieldFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: BorderSide(color: colors.tileBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: BorderSide(color: colors.tileBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: const BorderSide(
                        color: ColorsManager.primary,
                      ),
                    ),
                    contentPadding: EdgeInsets.all(AppSizes.p14),
                  ),
                ),
                SizedBox(height: AppSizes.h12),
                Text(
                  context.tr('course_rating_editable_note'),
                  textAlign: TextAlign.center,
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(fontSize: AppSizes.sp12),
                ),
                SizedBox(height: AppSizes.h16),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: context.tr('course_rating_submit'),
                        onPressed: state.canSubmit
                            ? () {
                                onSubmitted(state.rating);
                                Navigator.of(context).pop();
                              }
                            : null,
                      ),
                    ),
                    SizedBox(width: AppSizes.p10),
                    Expanded(
                      child: SecondaryButton(
                        label: context.tr('course_rating_skip'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseSummaryCard extends StatelessWidget {
  const _CourseSummaryCard({required this.data});

  final CourseHomeData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r12),
            child: AppRemoteImage(
              src: data.imageAsset,
              width: AppSizes.w(72),
              height: AppSizes.h(56),
              fit: BoxFit.cover,
              matchTextDirection: false,
              titleHint: data.titleKey,
              fallbackSeed: data.titleKey,
            ),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppAssetIcon(
                      AssetsManager.starIcon,
                      size: AppSizes.sp12,
                      color: ColorsManager.accent,
                    ),
                    SizedBox(width: AppSizes.p4),
                    Text(
                      context.tr(
                        'learning_rating',
                        args: [
                          data.rating.toStringAsFixed(1),
                          '5.0',
                        ],
                      ),
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                  ],
                ),
                SizedBox(height: AppSizes.h6),
                Text(
                  context.displayText(data.titleKey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.languageLabel(colors.onSurface).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                Text(
                  context.tr(
                    'course_home_stats_lectures_hours',
                    args: [
                      '${data.lecturesCount}',
                      '${data.hoursCount}',
                    ],
                  ),
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
