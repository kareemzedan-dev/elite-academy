import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_navigation_target.dart';
import 'package:elite_academy/features/catalog/presentation/views/section_courses_view.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/cubits/home_cubit.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_sheet_top_clipper.dart';
import 'package:elite_academy/features/services/domain/usecases/get_service_by_id_usecase.dart';
import 'package:elite_academy/features/services/presentation/views/service_details_view.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.banners,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<BannerEntity> banners;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  PageController? _controller;
  Timer? _autoScrollTimer;
  bool _navigating = false;

  static const _autoScrollInterval = Duration(seconds: 4);
  static const _scrollAnimationDuration = Duration(milliseconds: 400);

  /// Large multiplier for infinite scrolling illusion.
  static const _infiniteMultiplier = 1000;

  int get _realCount => widget.banners.length;
  int get _initialPage =>
      _infiniteMultiplier ~/ 2 * _realCount + widget.currentIndex;

  @override
  void initState() {
    super.initState();
    _initController();
    _startAutoScroll();
  }

  @override
  void didUpdateWidget(covariant HomeBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) {
      _controller?.dispose();
      _initController();
      _startAutoScroll();
    }
  }

  void _initController() {
    if (_realCount == 0) {
      _controller = null;
      return;
    }
    _controller = PageController(
      viewportFraction: 0.88,
      initialPage: _initialPage,
    );
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    if (_realCount <= 1) return;
    _autoScrollTimer = Timer.periodic(_autoScrollInterval, (_) {
      if (!mounted || _controller == null || !_controller!.hasClients) return;
      _controller!.nextPage(
        duration: _scrollAnimationDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  void _resetAutoScroll() {
    _startAutoScroll();
  }

  void _onPageChanged(int virtualIndex) {
    if (_realCount == 0) return;
    final realIndex = virtualIndex % _realCount;
    widget.onPageChanged(realIndex);
  }

  Future<void> _onBannerTap(BannerEntity banner) async {
    final target = banner.navigationTarget;
    debugPrint(
      '[BannerNavigation] bannerId=${banner.id} '
      'targetType=${target?.type.name ?? banner.coupon?.targetType ?? 'null'} '
      'targetId=${target?.targetId ?? banner.coupon?.targetId ?? 'null'}',
    );

    if (target == null || _navigating) return;
    _navigating = true;
    try {
      switch (target.type) {
        case BannerTargetType.coursesListing:
          if (!mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SectionCoursesView(
                section: 'all',
                titleKey: 'home_all_courses',
              ),
            ),
          );
        case BannerTargetType.course:
          if (!mounted) return;
          final match = context.read<HomeCubit>().matchForCourse(
            target.targetId,
          );
          debugPrint('[CourseEnrollmentUI] courseId=${target.targetId}');
          debugPrint('[CourseEnrollmentUI] enrolled=${match != null}');
          debugPrint(
            '[CourseEnrollmentUI] completed=${match?.isCompleted ?? false}',
          );
          debugPrint(
            '[CourseEnrollmentUI] CTA=${match?.debugCtaLabel ?? 'Buy'}',
          );
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => match == null
                  ? CourseDetailsView(courseId: target.targetId)
                  : CourseHomeView(
                      enrollmentId: match.enrollmentId,
                      courseId: target.targetId,
                    ),
            ),
          );
        case BannerTargetType.service:
          final result =
              await context.read<GetServiceByIdUseCase>()(target.targetId);
          if (!mounted) return;
          result.fold(
            onFailure: (failure) {
              debugPrint(
                '[BannerNavigation] service load failed '
                'targetId=${target.targetId} error=${failure.message}',
              );
            },
            onSuccess: (service) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ServiceDetailsView(service: service),
                ),
              );
            },
          );
      }
    } finally {
      _navigating = false;
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final sheet = isDark ? ColorsManager.sheetDark : ColorsManager.white;
    final bannerHeight = AppSizes.h(176);
    final cardRadius = AppSizes.r24;

    if (_realCount == 0) {
      return ClipPath(
        clipper: HomeSheetTopClipper(),
        child: ColoredBox(
          color: sheet,
          child: SizedBox(height: AppSizes.h14),
        ),
      );
    }

    return ClipPath(
      clipper: HomeSheetTopClipper(),
      child: ColoredBox(
        color: sheet,
        child: Column(
          children: [
            SizedBox(height: AppSizes.h14),
            GestureDetector(
              onPanDown: (_) => _autoScrollTimer?.cancel(),
              onPanEnd: (_) => _resetAutoScroll(),
              onPanCancel: _resetAutoScroll,
              child: SizedBox(
                height: bannerHeight,
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: _onPageChanged,
                  padEnds: true,
                  itemBuilder: (context, virtualIndex) {
                    final realIndex = virtualIndex % _realCount;
                    final banner = widget.banners[realIndex];
                    final isActive = realIndex == widget.currentIndex;
                    return AnimatedScale(
                      scale: isActive ? 1.0 : 0.96,
                      duration: const Duration(milliseconds: 220),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: AppSizes.p4),
                        child: GestureDetector(
                          onTap: () => _onBannerTap(banner),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(cardRadius),
                            child: AppRemoteImage(
                              src: banner.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: bannerHeight,
                              matchTextDirection: false,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: AppSizes.h12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_realCount, (index) {
                final isActive = index == widget.currentIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.symmetric(horizontal: AppSizes.p4),
                  width: isActive ? AppSizes.w(22) : AppSizes.w(8),
                  height: AppSizes.w(8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? ColorsManager.otpActiveBorder
                        : ColorsManager.handle,
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                  ),
                );
              }),
            ),
            SizedBox(height: AppSizes.h8),
          ],
        ),
      ),
    );
  }
}
