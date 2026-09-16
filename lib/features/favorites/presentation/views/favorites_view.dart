import 'package:easy_localization/easy_localization.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/presentation/cubits/favorites_cubit.dart';
import 'package:elite_academy/features/favorites/presentation/widgets/favorites_empty_state.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_cards_grid.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_search_field.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  static const String routeName = '/favorites';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FavoritesCubit(
        getFavoritesUseCase: context.read<GetFavoritesUseCase>(),
        removeFavoriteUseCase: context.read<RemoveFavoriteUseCase>(),
      )..load(),
      child: const _FavoritesBody(),
    );
  }
}

class _FavoritesBody extends StatelessWidget {
  const _FavoritesBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavoritesCubit>();

    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        return FeatureSheetScaffold(
          title: 'favorites_title'.tr(),
          backStyle: FeatureBackStyle.navy,
          body: switch (state) {
            FavoritesLoading() || FavoritesInitial() => Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  top: AppSizes.h16,
                ),
                child: const CourseCardsGridShimmer(
                  itemCount: 6,
                  shrinkWrap: false,
                  physics: AlwaysScrollableScrollPhysics(),
                ),
              ),
            FavoritesError(:final failure) => AppPullRefresh.fill(
                onRefresh: cubit.refresh,
                child: Center(
                child: TextButton.icon(
                  onPressed: cubit.load,
                  icon: const Icon(Icons.refresh),
                  label: Text(failureMessage(failure)),
                ),
                ),
              ),
            FavoritesEmpty() => AppPullRefresh.fill(
                onRefresh: cubit.refresh,
                child: const FavoritesEmptyState(),
              ),
            FavoritesLoaded() => Column(
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSizes.p16,
                      end: AppSizes.p16,
                      top: AppSizes.h16,
                      bottom: AppSizes.h8,
                    ),
                    child: HomeSearchField(onChanged: cubit.updateQuery),
                  ),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final query = state.query.trim().toLowerCase();
                        final courses = query.isEmpty
                            ? state.courses
                            : state.courses
                                .where(
                                  (course) => context
                                      .displayText(course.titleKey)
                                      .toLowerCase()
                                      .contains(query),
                                )
                                .toList();

                        return state.isEmpty
                            ? AppPullRefresh.fill(
                                onRefresh: cubit.refresh,
                                child: const FavoritesEmptyState(),
                              )
                            : AppPullRefresh(
                                onRefresh: cubit.refresh,
                                child: CourseCardsGrid(
                                courses: courses,
                                shrinkWrap: false,
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsetsDirectional.only(
                                  start: AppSizes.p16,
                                  end: AppSizes.p16,
                                  top: AppSizes.h8,
                                  bottom: AppSizes.h24,
                                ),
                                onFavoriteTap: cubit.toggleFavorite,
                              ),
                              );
                      },
                    ),
                  ),
                ],
              ),
          },
        );
      },
    );
  }
}
