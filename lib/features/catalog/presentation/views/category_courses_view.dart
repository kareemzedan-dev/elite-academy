import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/cubits/category_courses_cubit.dart';
import 'package:elite_academy/features/catalog/presentation/cubits/category_courses_state.dart';
import 'package:elite_academy/features/catalog/presentation/widgets/catalog_courses_empty_state.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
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
    return BlocProvider(
      create: (_) => CategoryCoursesCubit(
        category: category,
        getCoursesUseCase: context.read<GetCoursesUseCase>(),
        getFavoritesUseCase: context.read<GetFavoritesUseCase>(),
        addFavoriteUseCase: context.read<AddFavoriteUseCase>(),
        removeFavoriteUseCase: context.read<RemoveFavoriteUseCase>(),
        tokenStorage: context.read<TokenStorage>(),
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
    final cubit = context.read<CategoryCoursesCubit>();

    return BlocBuilder<CategoryCoursesCubit, CategoryCoursesState>(
      builder: (context, state) {
        return FeatureSheetScaffold(
          title: state.category.localizedName(context.locale),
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
                  onChanged: cubit.updateQuery,
                  onTap: null,
                  readOnly: false,
                  autofocus: false,
                  controller: cubit.searchController,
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
                      args: ['${state.totalCount}'],
                    ),
                    style: StylesManager.subtitleRegular(_resultsGold).copyWith(
                      fontSize: AppSizes.sp13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: switch (state.status) {
                  CategoryCoursesStatus.loading => CourseCardsGridShimmer(
                      itemCount: 6,
                      shrinkWrap: false,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.only(
                        start: AppSizes.p16,
                        end: AppSizes.p16,
                        bottom: AppSizes.h24,
                      ),
                    ),
                  CategoryCoursesStatus.error => AppPullRefresh.fill(
                      onRefresh: cubit.refresh,
                      child: Center(
                        child: TextButton.icon(
                          onPressed: cubit.load,
                          icon: const Icon(Icons.refresh),
                          label: Text(
                            failureMessage(
                              state.failure ??
                                  const UnknownFailure(message: 'error_unknown'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  CategoryCoursesStatus.empty => AppPullRefresh.fill(
                      onRefresh: cubit.refresh,
                      child: const CatalogCoursesEmptyState(),
                    ),
                  CategoryCoursesStatus.loaded =>
                    state.filteredCourses.isEmpty
                        ? AppPullRefresh.fill(
                            onRefresh: cubit.refresh,
                            child: const CatalogCoursesEmptyState(),
                          )
                        : AppPullRefresh(
                      onRefresh: cubit.refresh,
                      child: CourseCardsGrid(
                      courses: state.filteredCourses,
                      shrinkWrap: false,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.only(
                        start: AppSizes.p16,
                        end: AppSizes.p16,
                        bottom: AppSizes.h24,
                      ),
                      onFavoriteTap: (course) {
                        AuthRequiredAction.run(
                          context,
                          reason: AuthPromptReason.favorites,
                          onAuthenticated: () => cubit.toggleFavorite(course),
                        );
                      },
                    ),
                    ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
