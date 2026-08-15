import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/catalog/presentation/view_models/category_courses_view_model.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_cards_grid.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_search_field.dart';

class CategoryCoursesView extends StatelessWidget {
  const CategoryCoursesView({
    super.key,
    required this.category,
    this.initialQuery = '',
  });

  static const String routeName = '/category-courses';

  final CategoryItem category;
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CategoryCoursesViewModel(
        category: category,
        initialQuery: initialQuery,
      ),
      child: const _CategoryCoursesBody(),
    );
  }
}

class _CategoryCoursesBody extends StatelessWidget {
  const _CategoryCoursesBody();

  static const Color _resultsGold = Color(0xFFA68A64);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoryCoursesViewModel>();

    return FeatureSheetScaffold(
      title: context.tr(vm.category.titleKey),
      backStyle: FeatureBackStyle.light,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h16,
            ),
            child: HomeSearchField(
              onChanged: vm.updateQuery,
              onTap: null,
              readOnly: false,
              autofocus: false,
              controller: vm.searchController,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h14,
              bottom: AppSizes.h8,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.tr(
                  'category_results_count',
                  args: ['${vm.totalCount}'],
                ),
                style: StylesManager.subtitleRegular(_resultsGold).copyWith(
                  fontSize: AppSizes.sp13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: CourseCardsGrid(
              courses: vm.filteredCourses,
              shrinkWrap: false,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p16,
                end: AppSizes.p16,
                bottom: AppSizes.h24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
