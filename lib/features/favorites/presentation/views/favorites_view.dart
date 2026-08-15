import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/favorites/presentation/view_models/favorites_view_model.dart';
import 'package:elite_academy/features/favorites/presentation/widgets/favorites_empty_state.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_cards_grid.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_search_field.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  static const String routeName = '/favorites';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FavoritesViewModel(),
      child: const _FavoritesBody(),
    );
  }
}

class _FavoritesBody extends StatelessWidget {
  const _FavoritesBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritesViewModel>();
    final query = vm.query.trim().toLowerCase();
    final courses = query.isEmpty
        ? vm.courses
        : vm.courses
            .where(
              (course) =>
                  context.tr(course.titleKey).toLowerCase().contains(query),
            )
            .toList();

    return FeatureSheetScaffold(
      title: 'favorites_title'.tr(),
      backStyle: FeatureBackStyle.navy,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              top: AppSizes.h16,
              bottom: AppSizes.h8,
            ),
            child: HomeSearchField(onChanged: vm.updateQuery),
          ),
          Expanded(
            child: vm.isEmpty
                ? const FavoritesEmptyState()
                : CourseCardsGrid(
                    courses: courses,
                    shrinkWrap: false,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsetsDirectional.only(
                      start: AppSizes.p16,
                      end: AppSizes.p16,
                      top: AppSizes.h8,
                      bottom: AppSizes.h24,
                    ),
                    onFavoriteTap: vm.toggleFavorite,
                  ),
          ),
        ],
      ),
    );
  }
}
