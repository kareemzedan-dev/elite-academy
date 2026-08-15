import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/category_card.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  static const String routeName = '/categories';

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final categories = CatalogDemoData.categories;
    final crossAxisCount = AppSizes.isTablet || AppSizes.isDesktop ? 4 : 3;

    return FeatureSheetScaffold(
      title: context.tr('categories_title'),
      backStyle: FeatureBackStyle.navy,
      body: GridView.builder(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h20,
          bottom: AppSizes.h24,
        ),
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSizes.p12,
          mainAxisSpacing: AppSizes.p12,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (context, index) {
          final item = categories[index];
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
    );
  }
}
