import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_banners_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/catalog/presentation/views/section_courses_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/home/presentation/cubits/home_cubit.dart';
import 'package:elite_academy/features/home/presentation/cubits/home_state.dart';
import 'package:elite_academy/features/home/presentation/views/shell_tab_navigator.dart';
import 'package:elite_academy/features/home/presentation/widgets/category_card.dart';
import 'package:elite_academy/features/home/presentation/widgets/continue_learning_card.dart';
import 'package:elite_academy/features/home/presentation/widgets/course_cards_horizontal_list.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_search_field.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_section_header.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';
import 'package:elite_academy/features/search/presentation/views/search_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        getCategoriesUseCase: context.read<GetCategoriesUseCase>(),
        getCoursesUseCase: context.read<GetCoursesUseCase>(),
        getEnrollmentsUseCase: context.read<GetEnrollmentsUseCase>(),
        getBannersUseCase: context.read<GetBannersUseCase>(),
        getFavoritesUseCase: context.read<GetFavoritesUseCase>(),
        addFavoriteUseCase: context.read<AddFavoriteUseCase>(),
        removeFavoriteUseCase: context.read<RemoveFavoriteUseCase>(),
        tokenStorage: context.read<TokenStorage>(),
      ),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final sheet = isDark ? ColorsManager.sheetDark : ColorsManager.white;
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return ColoredBox(
          color: pageBg,
          child: RefreshIndicator(
            color: ColorsManager.primary,
            backgroundColor: sheet,
            onRefresh: context.read<HomeCubit>().refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverToBoxAdapter(
                child: ColoredBox(
                  color: ColorsManager.primary,
                  child: SafeArea(
                    bottom: false,
                    child: HomeHeader(
                      supportBadge: state.supportBadge,
                      notificationBadge: state.notificationBadge,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: AppSizes.h8)),
              SliverToBoxAdapter(
                child: state.isLoading
                    ? const HomeBannerShimmer()
                    : HomeBannerCarousel(
                        banners: state.banners,
                        currentIndex: state.bannerIndex,
                        onPageChanged:
                            context.read<HomeCubit>().onBannerChanged,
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
                          if (state.isLoading)
                            const HomeContentShimmer()
                          else ...[
                            if (state.continueCourse != null) ...[
                              HomeSectionHeader(
                                titleKey: 'home_continue_learning',
                                onViewAll: () {
                                  ShellTabNavigator.go(
                                    context,
                                    ShellTabNavigator.learning,
                                  );
                                },
                              ),
                              SizedBox(height: AppSizes.h12),
                              ContinueLearningCard(
                                course: state.continueCourse!,
                                onTap: () {
                                  final course = state.continueCourse!;
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => CourseHomeView(
                                        enrollmentId: course.enrollmentId,
                                        courseId: course.courseId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: AppSizes.h22),
                            ],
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
                                itemCount: state.categories.length,
                                separatorBuilder: (context, index) =>
                                    SizedBox(width: AppSizes.p10),
                                itemBuilder: (context, index) {
                                  final item = state.categories[index];
                                  return Align(
                                    alignment: Alignment.center,
                                    child: CategoryCard(
                                      item: item,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => CategoryCoursesView(
                                              category: item,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: AppSizes.h22),
                            if (state.featuredCourses.isNotEmpty) ...[
                            HomeSectionHeader(
                              titleKey: 'home_featured_courses',
                              leadingIconAsset: AssetsManager.starIcon,
                              onViewAll: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SectionCoursesView(
                                      section: 'featured',
                                      titleKey: 'home_featured_courses',
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: AppSizes.h12),
                            CourseCardsHorizontalList(
                              courses: state.featuredCourses,
                              onFavoriteTap: (course) {
                                AuthRequiredAction.run(
                                  context,
                                  reason: AuthPromptReason.favorites,
                                  onAuthenticated: () => context
                                      .read<HomeCubit>()
                                      .toggleFavorite(course),
                                );
                              },
                            ),
                            SizedBox(height: AppSizes.h22),
                            ],
                            if (state.recommendedCourses.isNotEmpty) ...[
                            HomeSectionHeader(
                              titleKey: 'home_recommended',
                              leadingIconAsset: AssetsManager.checklistIcon,
                              onViewAll: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SectionCoursesView(
                                      section: 'recommended',
                                      titleKey: 'home_recommended',
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: AppSizes.h12),
                            CourseCardsHorizontalList(
                              courses: state.recommendedCourses,
                              onFavoriteTap: (course) {
                                AuthRequiredAction.run(
                                  context,
                                  reason: AuthPromptReason.favorites,
                                  onAuthenticated: () => context
                                      .read<HomeCubit>()
                                      .toggleFavorite(course),
                                );
                              },
                            ),
                            ],
                          ],
                          SizedBox(height: AppSizes.h16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
