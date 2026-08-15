import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/learning/presentation/view_models/learning_view_model.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_course_card.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_empty_state.dart';
import 'package:elite_academy/features/learning/presentation/widgets/learning_filter_chips.dart';

class LearningView extends StatelessWidget {
  const LearningView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LearningViewModel(),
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
    final vm = context.watch<LearningViewModel>();
    final courses = vm.visibleCourses;

    return ColoredBox(
      color: ColorsManager.primary,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: HomeHeader(
              supportBadge: vm.supportBadge,
              notificationBadge: vm.notificationBadge,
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
              child: Column(
                children: [
                  SizedBox(height: AppSizes.h16),
                  LearningFilterChips(
                    selected: vm.filter,
                    onSelected: vm.selectFilter,
                  ),
                  SizedBox(height: AppSizes.h12),
                  Expanded(
                    child: courses.isEmpty
                        ? LearningEmptyState(
                            onExplore: () => _openCategories(context),
                          )
                        : ListView.separated(
                            padding: EdgeInsetsDirectional.only(
                              start: AppSizes.p16,
                              end: AppSizes.p16,
                              bottom: AppSizes.h24,
                            ),
                            itemCount: courses.length,
                            separatorBuilder: (_, _) =>
                                SizedBox(height: AppSizes.h12),
                            itemBuilder: (context, index) {
                              final course = courses[index];
                              return LearningCourseCard(
                                course: course,
                                onFavorite: () =>
                                    vm.toggleFavorite(course.id),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const CourseHomeView(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
