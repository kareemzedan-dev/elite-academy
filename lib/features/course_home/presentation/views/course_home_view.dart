import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_info_widgets.dart';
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
    this.orderId,
    this.data,
  });

  static const String routeName = '/course-home';

  /// Backend enrollment `_id` from `GET /student/enrollments`.
  final String? enrollmentId;

  /// Fallback: resolve enrollment via course id when enrollment id is unknown.
  final String? courseId;

  /// Fallback: resolve enrollment via the paid order id.
  final String? orderId;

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
          orderId: orderId,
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
        CourseHomeError(:final failure) => AppPullRefresh.fill(
            onRefresh: cubit.refresh,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSizes.p24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      AssetsManager.learningEmptyIllustration,
                      width: AppSizes.w(200),
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: AppSizes.h20),
                    Text(
                      failureMessage(failure),
                      textAlign: TextAlign.center,
                      style: StylesManager.subtitleRegular(
                        context.appColors.subtitle,
                      ).copyWith(
                        fontSize: AppSizes.sp15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: AppSizes.h12),
                    TextButton.icon(
                      onPressed: cubit.load,
                      icon: const Icon(Icons.refresh),
                      label: Text(context.tr('error_retry')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        CourseHomeLoaded() => AppPullRefresh(
            onRefresh: cubit.refresh,
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h8,
              bottom: AppSizes.h24,
            ),
            children: [
              CourseHomeProgressCard(data: state.data),
              if (state.data.isCompleted || state.data.progress >= 0.995) ...[
                SizedBox(height: AppSizes.h12),
                PrimaryButton(
                  label: context.tr('course_completion_view_certificate'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CertificateView(
                          courseId: state.data.courseId,
                          courseTitle: state.data.titleKey,
                        ),
                      ),
                    );
                  },
                ),
              ],
              if ((state.data.instructorId ?? '').trim().isNotEmpty &&
                  (state.data.courseId ?? '').trim().isNotEmpty) ...[
                SizedBox(height: AppSizes.h12),
                InstructorCard(
                  nameKey: (state.data.instructorName ?? '').trim().isEmpty
                      ? 'chat_instructor_fallback'
                      : state.data.instructorName!,
                  titleKey: 'chat_instructor_course_action',
                  avatarAsset: state.data.instructorAvatarUrl ?? '',
                  onChat: () => ChatNavigator.openThread(
                    context,
                    target: ChatThreadTarget(
                      type: ChatConversationType.instructor,
                      instructorId: state.data.instructorId,
                      courseId: state.data.courseId,
                      title: state.data.instructorName,
                      subtitle: state.data.titleKey,
                      avatarUrl: state.data.instructorAvatarUrl,
                    ),
                  ),
                ),
              ],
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
        if (item.type == CourseHomeItemType.lesson &&
            item.state != CourseHomeItemState.locked)
          LessonPlayerNavTarget(
            id: item.id,
            kind: LessonPlayerNavKind.lesson,
          ),
  ];
}
