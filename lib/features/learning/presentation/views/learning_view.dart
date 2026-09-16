import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';
import 'package:elite_academy/features/learning/presentation/cubits/learning_cubit.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_course_card.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_empty_state.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_filter_chips.dart';

class LearningView extends StatelessWidget {
  const LearningView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LearningCubit(
        getEnrollmentsUseCase: context.read<GetEnrollmentsUseCase>(),
      )..load(),
      child: const _LearningBody(),
    );
  }
}

class _LearningBody extends StatelessWidget {
  const _LearningBody();

  void _openCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CategoriesView(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<LearningCubit>();

    return BlocBuilder<LearningCubit, LearningState>(
      builder: (context, state) {
        final supportBadge = switch (state) {
          LearningLoaded(:final supportBadge) => supportBadge,
          LearningEmpty(:final supportBadge) => supportBadge,
          LearningError(:final supportBadge) => supportBadge,
          _ => 0,
        };
        final notificationBadge = switch (state) {
          LearningLoaded(:final notificationBadge) => notificationBadge,
          LearningEmpty(:final notificationBadge) => notificationBadge,
          LearningError(:final notificationBadge) => notificationBadge,
          _ => 0,
        };

        return ColoredBox(
          color: ColorsManager.primary,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: HomeHeader(
                  supportBadge: supportBadge,
                  notificationBadge: notificationBadge,
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? colors.sheet
                        : ColorsManager.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.r32),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: switch (state) {
                    LearningLoading() || LearningInitial() =>
                      const LearningListShimmer(),
                    LearningError(:final failure) => AppPullRefresh.fill(
                        onRefresh: cubit.refresh,
                        child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSizes.p16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                failureMessage(failure),
                                textAlign: TextAlign.center,
                                style: StylesManager.subtitleRegular(
                                  colors.subtitle,
                                ),
                              ),
                              SizedBox(height: AppSizes.h16),
                              TextButton.icon(
                                onPressed: cubit.load,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                        ),
                      ),
                    LearningEmpty() => Column(
                        children: [
                          SizedBox(height: AppSizes.h16),
                          LearningFilterChips(
                            selected: LearningFilter.all,
                            onSelected: (_) {},
                          ),
                          SizedBox(height: AppSizes.h12),
                          Expanded(
                            child: AppPullRefresh.fill(
                              onRefresh: cubit.refresh,
                              child: LearningEmptyState(
                              onExplore: () => _openCategories(context),
                            ),
                            ),
                          ),
                        ],
                      ),
                    LearningLoaded() => Column(
                        children: [
                          SizedBox(height: AppSizes.h16),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.p16,
                            ),
                            child: _LearningAnalysisCard(state: state),
                          ),
                          SizedBox(height: AppSizes.h12),
                          LearningFilterChips(
                            selected: state.filter,
                            onSelected: cubit.selectFilter,
                          ),
                          SizedBox(height: AppSizes.h12),
                          Expanded(
                            child: state.visibleCourses.isEmpty
                                ? AppPullRefresh.fill(
                                    onRefresh: cubit.refresh,
                                    child: LearningEmptyState(
                                    onExplore: () => _openCategories(context),
                                  ),
                                  )
                                : AppPullRefresh(
                                    onRefresh: cubit.refresh,
                                    child: ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsetsDirectional.only(
                                      start: AppSizes.p16,
                                      end: AppSizes.p16,
                                      bottom: AppSizes.h24,
                                    ),
                                    itemCount: state.visibleCourses.length,
                                    separatorBuilder: (_, _) =>
                                        SizedBox(height: AppSizes.h12),
                                    itemBuilder: (context, index) {
                                      final course =
                                          state.visibleCourses[index];
                                      return LearningCourseCard(
                                        course: course,
                                        onFavorite: () => cubit
                                            .toggleFavorite(course.courseId),
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => CourseHomeView(
                                                enrollmentId:
                                                    course.enrollmentId,
                                                courseId: course.courseId,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                  ),
                          ),
                        ],
                      ),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LearningAnalysisCard extends StatelessWidget {
  const _LearningAnalysisCard({required this.state});

  final LearningLoaded state;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    Widget chip(String label, String value) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp11),
            ),
            SizedBox(height: AppSizes.h4),
            Text(
              value,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontSize: AppSizes.sp14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('learning_analysis_title'),
            style: StylesManager.languageLabel(colors.onSurface).copyWith(
              fontSize: AppSizes.sp14,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          Row(
            children: [
              chip(
                context.tr('learning_analysis_enrolled'),
                '${state.enrolledCount}',
              ),
              chip(
                context.tr('learning_analysis_completed'),
                '${state.completedCount}',
              ),
            ],
          ),
          SizedBox(height: AppSizes.h10),
          Row(
            children: [
              chip(
                context.tr('learning_analysis_avg_progress'),
                '${state.avgProgressPercent.toStringAsFixed(0)}%',
              ),
              chip(
                context.tr('learning_analysis_time'),
                '${state.totalTimeSpentMinutes}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
