import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_share.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_by_id_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_reviews_usecase.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/course_details/presentation/cubits/course_details_cubit.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_about_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_content_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_info_widgets.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_reviews_tab.dart';
import 'package:elite_academy/features/course_details/presentation/widgets/course_segmented_tabs.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_confirm_sheet.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';

class CourseDetailsView extends StatelessWidget {
  const CourseDetailsView({
    super.key,
    this.courseId,
    this.data,
  });

  static const String routeName = '/course-details';

  final String? courseId;
  final CourseDetailsData? data;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CourseDetailsCubit(
        getCourseByIdUseCase: context.read<GetCourseByIdUseCase>(),
        getCourseReviewsUseCase: context.read<GetCourseReviewsUseCase>(),
        getFavoritesUseCase: context.read<GetFavoritesUseCase>(),
        addFavoriteUseCase: context.read<AddFavoriteUseCase>(),
        removeFavoriteUseCase: context.read<RemoveFavoriteUseCase>(),
        getEnrollmentsUseCase: context.read<GetEnrollmentsUseCase>(),
        tokenStorage: context.read<TokenStorage>(),
        courseId: courseId ?? '',
        initialData: data,
      ),
      child: const _CourseDetailsBody(),
    );
  }
}

class _CourseDetailsBody extends StatelessWidget {
  const _CourseDetailsBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
      builder: (context, state) {
        final cubit = context.read<CourseDetailsCubit>();

        return FeatureSheetScaffold(
          title: context.tr('course_details_page_title'),
          backStyle: FeatureBackStyle.navy,
          footer: state.status == CourseDetailsStatus.loaded && state.data != null
              ? SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSizes.p16,
                      end: AppSizes.p16,
                      bottom: AppSizes.h12,
                      top: AppSizes.h8,
                    ),
                    child: PrimaryButton(
                      label: context.tr(
                        state.enrollment == null
                            ? 'course_details_subscribe'
                            : state.enrollment!.isCompleted
                                ? 'learning_status_completed'
                                : 'home_continue_learning',
                      ),
                      onPressed: () {
                        final enrollment = state.enrollment;
                        if (enrollment != null) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CourseHomeView(
                                enrollmentId: enrollment.enrollmentId,
                                courseId: cubit.courseId,
                              ),
                            ),
                          );
                          return;
                        }
                        debugPrint(
                          '[OrderFlow] Buy clicked → navigation only '
                          '(courseId=${cubit.courseId})',
                        );
                        AuthRequiredAction.run(
                          context,
                          reason: AuthPromptReason.enroll,
                          onAuthenticated: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => OrderSummaryView(
                                  data: OrderSummaryData.fromCourse(
                                    state.data!,
                                    courseId: cubit.courseId,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                )
              : null,
          body: switch (state.status) {
            CourseDetailsStatus.loading ||
            CourseDetailsStatus.initial =>
              const CourseDetailsShimmer(),
            CourseDetailsStatus.error => AppPullRefresh.fill(
                onRefresh: cubit.refresh,
                child: Center(
                child: TextButton.icon(
                  onPressed: cubit.load,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    failureMessage(
                      state.failure ?? const UnknownFailure(),
                    ),
                  ),
                ),
                ),
              ),
            CourseDetailsStatus.empty => AppPullRefresh.fill(
                onRefresh: cubit.refresh,
                child: Center(
                child: Text(
                  context.tr('error_not_found'),
                  style: StylesManager.subtitleRegular(colors.subtitle),
                ),
                ),
              ),
            CourseDetailsStatus.loaded => _LoadedBody(
                data: state.data!,
                state: state,
                cubit: cubit,
              ),
          },
        );
      },
    );
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({
    required this.data,
    required this.state,
    required this.cubit,
  });

  final CourseDetailsData data;
  final CourseDetailsState state;
  final CourseDetailsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppPullRefresh(
      onRefresh: cubit.refresh,
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h16,
        bottom: AppSizes.h8,
      ),
      children: [
        _CourseHeroImage(
          imageAsset: data.imageAsset,
          titleHint: data.titleKey,
          categoryId: data.categoryId,
          fallbackSeed: data.courseId,
          isFavorite: state.isFavorite,
          onShare: () {
            AppShare.shareCourse(
              title: context.displayText(data.titleKey),
              courseId: data.courseId ?? cubit.courseId,
            );
          },
          onFavorite: () {
            AuthRequiredAction.run(
              context,
              reason: AuthPromptReason.favorites,
              onAuthenticated: cubit.toggleFavorite,
            );
          },
        ),
        SizedBox(height: AppSizes.h14),
        Text(
          // API titles are plain strings; .tr() returns them unchanged.
          context.displayText(data.titleKey),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp18,
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),
        SizedBox(height: AppSizes.h10),
        Row(
          children: [
            CoursePriceRow(price: data.price),
            const Spacer(),
            AppAssetIcon(
              AssetsManager.starIcon,
              size: AppSizes.sp14,
              color: ColorsManager.accent,
            ),
            SizedBox(width: AppSizes.p4),
            Text(
              '${data.rating.toStringAsFixed(1)} / ${data.reviewsScore.toStringAsFixed(1)}',
              style: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
          ],
        ),
        SizedBox(height: AppSizes.h14),
        if (data.instructorNameKey.trim().isNotEmpty ||
            data.instructorTitleKey.trim().isNotEmpty ||
            data.instructorAvatar.trim().isNotEmpty) ...[
          InstructorCard(
            nameKey: data.instructorNameKey,
            titleKey: data.instructorTitleKey,
            avatarAsset: data.instructorAvatar,
            onChat: (data.instructorId ?? '').trim().isEmpty ||
                    (data.courseId ?? '').trim().isEmpty
                ? null
                : () => _openInstructorChat(context),
          ),
          SizedBox(height: AppSizes.h16),
        ] else
          SizedBox(height: AppSizes.h16),
        CourseSegmentedTabs(
          selected: state.tab,
          onChanged: cubit.selectTab,
        ),
        SizedBox(height: AppSizes.h14),
        switch (state.tab) {
          CourseDetailsTab.about => CourseAboutTab(data: data),
          CourseDetailsTab.content => CourseContentTab(
              sections: data.sections,
              isExpanded: state.isSectionExpanded,
              onToggle: cubit.toggleSection,
            ),
          CourseDetailsTab.reviews => CourseReviewsTab(data: data),
        },
      ],
    ),
    );
  }

  void _openInstructorChat(BuildContext context) {
    if (state.enrollment == null) {
      ProfileConfirmSheet.show<void>(
        context,
        sheet: ProfileConfirmSheet(
          illustrationAsset: AssetsManager.chatEmptyIllustration,
          titleKey: 'chat_instructor_gated_title',
          subtitleKey: 'chat_instructor_gated_body',
          primaryLabelKey: 'chat_instructor_gated_cta',
          secondaryLabelKey: 'chat_instructor_gated_back',
          onPrimary: () {
            Navigator.of(context).pop();
            AuthRequiredAction.run(
              context,
              reason: AuthPromptReason.enroll,
              onAuthenticated: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => OrderSummaryView(
                      data: OrderSummaryData.fromCourse(
                        data,
                        courseId: cubit.courseId,
                      ),
                    ),
                  ),
                );
              },
            );
          },
          onSecondary: () => Navigator.of(context).pop(),
        ),
      );
      return;
    }

    ChatNavigator.openThread(
      context,
      target: ChatThreadTarget(
        type: ChatConversationType.instructor,
        instructorId: data.instructorId,
        courseId: data.courseId,
        title: data.instructorNameKey,
        subtitle: data.titleKey,
        avatarUrl: data.instructorAvatar,
      ),
    );
  }
}

class _CourseHeroImage extends StatelessWidget {
  const _CourseHeroImage({
    required this.imageAsset,
    required this.isFavorite,
    required this.onFavorite,
    required this.onShare,
    this.titleHint,
    this.categoryId,
    this.fallbackSeed,
  });

  final String imageAsset;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onShare;
  final String? titleHint;
  final String? categoryId;
  final String? fallbackSeed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppRemoteImage(
              src: imageAsset,
              fit: BoxFit.cover,
              matchTextDirection: false,
              titleHint: titleHint,
              categoryId: categoryId,
              fallbackSeed: fallbackSeed,
            ),
            Positioned(
              top: AppSizes.p10,
              left: AppSizes.p10,
              child: Row(
                children: [
                  _CircleAction(
                    asset: AssetsManager.shareIcon,
                    onTap: onShare,
                  ),
                  SizedBox(width: AppSizes.p8),
                  _CircleAction(
                    onTap: onFavorite,
                    child: isFavorite
                        ? Icon(
                            Icons.favorite_rounded,
                            size: AppSizes.iconField,
                            color: ColorsManager.error,
                          )
                        : AppAssetIcon(
                            AssetsManager.heartIcon,
                            size: AppSizes.iconField,
                            color: const Color(0xFF898A8A),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.onTap,
    this.asset,
    this.child,
    this.color,
  }) : assert(asset != null || child != null);

  final VoidCallback onTap;
  final String? asset;
  final Widget? child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsManager.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: AppSizes.w(34),
          height: AppSizes.w(34),
          child: Center(
            child: child ??
                AppAssetIcon(
                  asset!,
                  size: AppSizes.iconField,
                  color: color ?? const Color(0xFF898A8A),
                ),
          ),
        ),
      ),
    );
  }
}
