import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/home/presentation/view_models/home_view_model.dart';
import 'package:elite_academy/features/home/presentation/widgets/category_card.dart';
import 'package:elite_academy/features/home/presentation/widgets/continue_learning_card.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_cards_grid.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_search_field.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_section_header.dart';
import 'package:elite_academy/features/search/presentation/views/search_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final isDark = context.isDarkMode;
    final sheet = isDark ? ColorsManager.sheetDark : ColorsManager.white;
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return ColoredBox(
      color: ColorsManager.primary,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: HomeHeader(
                supportBadge: vm.supportBadge,
                notificationBadge: vm.notificationBadge,
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: AppSizes.h8)),
          SliverToBoxAdapter(
            child: HomeBannerCarousel(
              banners: vm.banners,
              currentIndex: vm.bannerIndex,
              onPageChanged: vm.onBannerChanged,
            ),
          ),
          SliverToBoxAdapter(
            child: ColoredBox(
              color: sheet,
              child: ColoredBox(
                color: pageBg,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSizes.p16,
                    end: AppSizes.p16,
                    top: AppSizes.h8,
                    bottom: AppSizes.h24,
                  ),
                  child: Column(
                    children: [
                      HomeSearchField(
                        readOnly: true,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SearchView(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: AppSizes.h20),
                      const HomeSectionHeader(
                        titleKey: 'home_continue_learning',
                      ),
                      SizedBox(height: AppSizes.h12),
                      ContinueLearningCard(course: vm.continueCourse),
                      SizedBox(height: AppSizes.h22),
                      HomeSectionHeader(
                        titleKey: 'home_explore_categories',
                        leadingIcon: Icon(
                          Icons.apps_rounded,
                          size: AppSizes.iconField,
                          color: ColorsManager.otpActiveBorder,
                        ),
                        onViewAll: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CategoriesView(),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: AppSizes.h12),
                      SizedBox(
                        height: AppSizes.h(100),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: vm.categories.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(width: AppSizes.p10),
                          itemBuilder: (context, index) {
                            final item = vm.categories[index];
                            return Align(
                              alignment: Alignment.center,
                              child: CategoryCard(
                                item: item,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          CategoryCoursesView(category: item),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: AppSizes.h22),
                      const HomeSectionHeader(
                        titleKey: 'home_featured_courses',
                        leadingIconAsset: AssetsManager.starIcon,
                      ),
                      SizedBox(height: AppSizes.h12),
                      CourseCardsGrid(courses: vm.featuredCourses),
                      SizedBox(height: AppSizes.h22),
                      const HomeSectionHeader(
                        titleKey: 'home_recommended',
                        leadingIconAsset: AssetsManager.checklistIcon,
                      ),
                      SizedBox(height: AppSizes.h12),
                      CourseCardsGrid(courses: vm.recommendedCourses),
                      SizedBox(height: AppSizes.h16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
