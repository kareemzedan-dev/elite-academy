import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/app_shimmer.dart';
import 'package:elite_academy/features/instructor/domain/entities/instructor_analytics_entity.dart';
import 'package:elite_academy/features/instructor/domain/usecases/get_instructor_analytics_usecase.dart';
import 'package:elite_academy/features/instructor/presentation/cubits/instructor_analytics_cubit.dart';

class InstructorAnalyticsView extends StatelessWidget {
  const InstructorAnalyticsView({super.key});

  static const routeName = '/instructor-analytics';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InstructorAnalyticsCubit(
        getInstructorAnalyticsUseCase:
            context.read<GetInstructorAnalyticsUseCase>(),
      ),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<InstructorAnalyticsCubit>().state;
    final colors = context.appColors;

    return FeatureSheetScaffold(
      title: context.tr('instructor_analytics_title'),
      backStyle: FeatureBackStyle.navy,
      body: switch (state.status) {
        InstructorAnalyticsStatus.loading => ListView(
            padding: EdgeInsets.all(AppSizes.p16),
            children: List.generate(
              4,
              (_) => Padding(
                padding: EdgeInsets.only(bottom: AppSizes.h12),
                child: AppShimmer(
                  child: Container(
                    height: AppSizes.h(72),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                    ),
                  ),
                ),
              ),
            ),
          ),
        InstructorAnalyticsStatus.error => AppPullRefresh.fill(
            onRefresh: context.read<InstructorAnalyticsCubit>().refresh,
            child: Center(
            child: Padding(
              padding: EdgeInsets.all(AppSizes.p24),
              child: Text(
                failureMessage(
                  state.failure ?? const UnknownFailure(),
                ),
                textAlign: TextAlign.center,
                style: StylesManager.subtitleRegular(colors.subtitle),
              ),
            ),
            ),
          ),
        InstructorAnalyticsStatus.loaded => _Loaded(bundle: state.bundle!),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.bundle});

  final InstructorAnalyticsBundle bundle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final o = bundle.overview;

    Widget card(String label, String value) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSizes.p14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSizes.r16),
          border: Border.all(color: colors.tileBorder.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
            SizedBox(height: AppSizes.h6),
            Text(
              value,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontSize: AppSizes.sp16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return AppPullRefresh(
      onRefresh: context.read<InstructorAnalyticsCubit>().refresh,
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(AppSizes.p16),
      children: [
        card(
          context.tr('instructor_analytics_courses'),
          '${o.publishedCourses}/${o.totalCourses}',
        ),
        SizedBox(height: AppSizes.h10),
        card(
          context.tr('instructor_analytics_students'),
          '${o.uniqueStudents}',
        ),
        SizedBox(height: AppSizes.h10),
        card(
          context.tr('instructor_analytics_enrollments'),
          '${o.totalEnrollments}',
        ),
        SizedBox(height: AppSizes.h10),
        card(
          context.tr('instructor_analytics_rating'),
          '${o.avgRating.toStringAsFixed(1)} (${o.reviewCount})',
        ),
        SizedBox(height: AppSizes.h10),
        card(
          context.tr('instructor_analytics_revenue'),
          o.revenueAmount.toStringAsFixed(2),
        ),
        SizedBox(height: AppSizes.h20),
        Text(
          context.tr('instructor_analytics_per_course'),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp15,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.h10),
        for (final c in bundle.courses) ...[
          card(
            c.title,
            context.tr(
              'instructor_analytics_course_row',
              args: [
                '${c.enrollments}',
                c.completionRatePercent.toStringAsFixed(0),
                c.avgRating.toStringAsFixed(1),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h10),
        ],
      ],
    ),
    );
  }
}
