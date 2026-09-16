import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';
import 'package:elite_academy/features/search/presentation/cubits/search_cubit.dart';
import 'package:elite_academy/features/search/presentation/widgets/search_widgets.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key, this.initialQuery = ''});

  static const String routeName = '/search';

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(
        getCoursesUseCase: context.read<GetCoursesUseCase>(),
        initialQuery: initialQuery,
      ),
      child: const _SearchBody(),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<SearchCubit>();

    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        final suggestions = state.suggestions;

        return Scaffold(
          backgroundColor: colors.sheet,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Column(
              children: [
                SizedBox(height: AppSizes.h8),
                Center(
                  child: Container(
                    width: AppSizes.w(40),
                    height: AppSizes.h(4),
                    decoration: BoxDecoration(
                      color: colors.handle,
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                    ),
                  ),
                ),
                SearchHeaderBar(
                  controller: cubit.controller,
                  onCancel: () => Navigator.of(context).maybePop(),
                  onClear: cubit.clear,
                ),
                Expanded(
                  child: suggestions.isEmpty
                      ? AppPullRefresh.fill(
                          onRefresh: cubit.refresh,
                          child: const SizedBox.shrink(),
                        )
                      : AppPullRefresh(
                          onRefresh: cubit.refresh,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: suggestions.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 1,
                              indent: AppSizes.p16,
                              endIndent: AppSizes.p16,
                              color: colors.divider.withValues(alpha: 0.7),
                            ),
                            itemBuilder: (context, index) {
                              final title = suggestions[index];
                              return SearchSuggestionTile(
                                labelKey: title,
                                query: state.query,
                                onTap: () => _openSuggestion(
                                  context,
                                  state,
                                  title,
                                ),
                                onFill: () {
                                  cubit.applySuggestion(title);
                                },
                              );
                            },
                          ),
                        ),
                ),
                if (state.hasQuery)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSizes.p16,
                      end: AppSizes.p16,
                      bottom: AppSizes.h16,
                      top: AppSizes.h8,
                    ),
                    child: PrimaryButton(
                      label: context.tr('search_view_results'),
                      onPressed: () => _openResults(context, state.query),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openSuggestion(
    BuildContext context,
    SearchState state,
    String title,
  ) {
    CourseCardData? match;
    for (final course in state.allCourses) {
      if (course.titleKey == title) {
        match = course;
        break;
      }
    }
    if (match?.id != null && match!.id!.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseDetailsView(courseId: match!.id),
        ),
      );
      return;
    }
    _openResults(context, title);
  }

  void _openResults(BuildContext context, String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryCoursesView(
          category: CategoryItem(
            id: '',
            name: query.trim().isEmpty
                ? 'categories_title'.tr()
                : query,
            courseCount: 0,
            accentColor: const Color(0xFF7A5C9E),
            iconData: Icons.search_rounded,
          ),
          initialQuery: query,
        ),
      ),
    );
  }
}
