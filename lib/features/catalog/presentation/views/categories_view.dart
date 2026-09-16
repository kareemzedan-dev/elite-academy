import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/cubits/categories_cubit.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/category_card.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  static const String routeName = '/categories';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoriesCubit(
        getCategoriesUseCase: context.read<GetCategoriesUseCase>(),
      ),
      child: const _CategoriesBody(),
    );
  }
}

class _CategoriesBody extends StatelessWidget {
  const _CategoriesBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final crossAxisCount = AppSizes.categoryGridCrossAxisCount;

    return FeatureSheetScaffold(
      title: context.tr('categories_title'),
      backStyle: FeatureBackStyle.navy,
      body: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          return switch (state.status) {
            CategoriesStatus.loading => const CategoryGridShimmer(),
            CategoriesStatus.error => AppPullRefresh.fill(
                onRefresh: context.read<CategoriesCubit>().refresh,
                child: Center(
                  child: TextButton.icon(
                    onPressed: context.read<CategoriesCubit>().load,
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
            CategoriesStatus.empty => AppPullRefresh.fill(
                onRefresh: context.read<CategoriesCubit>().refresh,
                child: Center(
                  child: Text(context.tr('error_not_found')),
                ),
              ),
            CategoriesStatus.loaded => AppPullRefresh(
                onRefresh: context.read<CategoriesCubit>().refresh,
                child: GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  top: AppSizes.h20,
                  bottom: AppSizes.h24,
                ),
                itemCount: state.categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: AppSizes.p12,
                  mainAxisSpacing: AppSizes.p12,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (context, index) {
                  final item = state.categories[index];
                  return CategoryCard(
                    item: item,
                    expand: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CategoryCoursesView(category: item),
                        ),
                      );
                    },
                  );
                },
              ),
              ),
          };
        },
      ),
    );
  }
}
