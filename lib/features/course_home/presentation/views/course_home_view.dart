import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/course_home/domain/entities/course_home_data.dart';
import 'package:elite_academy/features/course_home/presentation/cubits/course_home_cubit.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_about_tab.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_progress_card.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_section_card.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_home_segmented_tabs.dart';
import 'package:elite_academy/features/course_home/presentation/widgets/course_rating_sheet.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollment_detail_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';
import 'package:elite_academy/features/lesson_player/domain/entities/lesson_player_nav_target.dart';

class CourseHomeView extends StatelessWidget {
  const CourseHomeView({
    super.key,
    this.enrollmentId,
    this.courseId,
    this.data,
  });

  static const String routeName = '/course-home';

  /// Backend enrollment `_id` from `GET /student/enrollments`.
  final String? enrollmentId;

  /// Fallback: resolve enrollment via course id when enrollment id is unknown.
  final String? courseId;

  final CourseHomeData? data;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = CourseHomeCubit(
          getEnrollmentDetailUseCase:
              context.read<GetEnrollmentDetailUseCase>(),
          getEnrollmentsUseCase: context.read<GetEnrollmentsUseCase>(),
          enrollmentId: enrollmentId ?? '',
          courseId: courseId,
          initialData: data,
        );
        if (data == null) {
          cubit.load();
        }
        return cubit;
      },
      child: const _CourseHomeBody(),
    );
  }
}

class _CourseHomeBody extends StatelessWidget {
  const _CourseHomeBody();

  Future<void> _openRating(BuildContext context, CourseHomeLoaded state) async {
    final cubit = context.read<CourseHomeCubit>();
    await CourseRatingSheet.show(
      context,
      data: state.data,
      initialRating: state.userRating,
      onSubmitted: cubit.updateUserRating,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CourseHomeCubit>();
    final state = cubit.state;

    return FeatureSheetScaffold(
      title: context.tr('course_home_title'),
      backStyle: FeatureBackStyle.navy,
      body: switch (state) {
        CourseHomeLoading() => const CourseHomeShimmer(),
        CourseHomeError(:final failure) => Center(
            child: TextButton.icon(
              onPressed: cubit.load,
              icon: const Icon(Icons.refresh),
              label: Text(failureMessage(failure)),
            ),
          ),
        CourseHomeLoaded() => ListView(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h8,
              bottom: AppSizes.h24,
            ),
            children: [
              CourseHomeProgressCard(data: state.data),
              SizedBox(height: AppSizes.h16),
              CourseHomeSegmentedTabs(
                selected: state.tab,
                onChanged: cubit.selectTab,
              ),
              SizedBox(height: AppSizes.h16),
              if (state.tab == CourseHomeTab.content)
                ...[
                  for (var i = 0; i < state.data.sections.length; i++) ...[
                    if (i > 0) SizedBox(height: AppSizes.h12),
                    CourseHomeSectionCard(
                      section: state.data.sections[i],
                      expanded:
                          state.isExpanded(state.data.sections[i].id),
                      onToggle: () =>
                          cubit.toggleSection(state.data.sections[i].id),
                      playlist: _playlistFromSections(state.data.sections),
                    ),
                  ],
                ]
              else
                CourseHomeAboutTab(
                  data: state.data,
                  userRating: state.userRating,
                  onEditRating: () => _openRating(context, state),
                ),
            ],
          ),
      },
    );
  }
}

List<LessonPlayerNavTarget> _playlistFromSections(
  List<CourseHomeSection> sections,
) {
  return [
    for (final section in sections)
      for (final item in section.items)
        if (item.state != CourseHomeItemState.locked)
          LessonPlayerNavTarget(
            id: item.id,
            kind: switch (item.type) {
              CourseHomeItemType.lesson => LessonPlayerNavKind.lesson,
              CourseHomeItemType.quiz => LessonPlayerNavKind.quiz,
              CourseHomeItemType.assignment => LessonPlayerNavKind.assignment,
            },
          ),
  ];
}
