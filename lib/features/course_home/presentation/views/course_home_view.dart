import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/presentation/view_models/course_home_view_model.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_about_tab.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_progress_card.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_section_card.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_segmented_tabs.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_rating_sheet.dart';

class CourseHomeView extends StatelessWidget {
  const CourseHomeView({super.key, this.data});

  static const String routeName = '/course-home';

  final CourseHomeData? data;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CourseHomeViewModel(data: data),
      child: const _CourseHomeBody(),
    );
  }
}

class _CourseHomeBody extends StatelessWidget {
  const _CourseHomeBody();

  Future<void> _openRating(BuildContext context) async {
    final vm = context.read<CourseHomeViewModel>();
    await CourseRatingSheet.show(
      context,
      data: vm.data,
      initialRating: vm.userRating,
      onSubmitted: vm.updateUserRating,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CourseHomeViewModel>();

    return FeatureSheetScaffold(
      title: context.tr('course_home_title'),
      backStyle: FeatureBackStyle.navy,
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h8,
          bottom: AppSizes.h24,
        ),
        children: [
          CourseHomeProgressCard(data: vm.data),
          SizedBox(height: AppSizes.h16),
          CourseHomeSegmentedTabs(
            selected: vm.tab,
            onChanged: vm.selectTab,
          ),
          SizedBox(height: AppSizes.h16),
          if (vm.tab == CourseHomeTab.content)
            ...[
              for (var i = 0; i < vm.data.sections.length; i++) ...[
                if (i > 0) SizedBox(height: AppSizes.h12),
                CourseHomeSectionCard(
                  section: vm.data.sections[i],
                  expanded: vm.isExpanded(vm.data.sections[i].id),
                  onToggle: () => vm.toggleSection(vm.data.sections[i].id),
                ),
              ],
            ]
          else
            CourseHomeAboutTab(
              data: vm.data,
              userRating: vm.userRating,
              onEditRating: () => _openRating(context),
            ),
        ],
      ),
    );
  }
}
