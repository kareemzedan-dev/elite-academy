import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/shimmer/app_shimmer.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_sheet_top_clipper.dart';

// ─── Course grid card (matches CourseGridCard) ─────────────────────────────

class CourseGridCardShimmer extends StatelessWidget {
  const CourseGridCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.r20),
        color: surface,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(12),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 54,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppShimmerBox(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.r20),
                  ),
                ),
                Positioned(
                  top: AppSizes.w(2),
                  left: AppSizes.w(2),
                  child: AppShimmerCircle(
                    size: AppSizes.iconField + AppSizes.p6,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 46,
            child: Padding(
              padding: EdgeInsets.all(AppSizes.p10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmerLine(width: AppSizes.w(56), height: AppSizes.h(10)),
                  SizedBox(height: AppSizes.h6),
                  const AppShimmerLine(widthFactor: 1),
                  SizedBox(height: AppSizes.h4),
                  const AppShimmerLine(widthFactor: 0.72),
                  const Spacer(),
                  AppShimmerLine(width: AppSizes.w(64), height: AppSizes.h(12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Responsive grid of [CourseGridCardShimmer] — same metrics as [CourseCardsGrid].
class CourseCardsGridShimmer extends StatelessWidget {
  const CourseCardsGridShimmer({
    super.key,
    this.itemCount = 4,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.padding,
  });

  final int itemCount;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppSizes.isTablet || AppSizes.isDesktop ? 3 : 2;
    final aspect = AppSizes.isMobile ? 0.70 : 0.76;

    return AppShimmer(
      child: GridView.builder(
        shrinkWrap: shrinkWrap,
        physics: physics,
        padding: padding,
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSizes.p12,
          mainAxisSpacing: AppSizes.p12,
          childAspectRatio: aspect,
        ),
        itemBuilder: (_, __) => const CourseGridCardShimmer(),
      ),
    );
  }
}

// ─── Category card (matches CategoryCard) ──────────────────────────────────

class CategoryCardShimmer extends StatelessWidget {
  const CategoryCardShimmer({super.key, this.expand = false});

  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;
    final width = AppSizes.w(100);
    final height = AppSizes.h(90);

    final card = Container(
      width: expand ? double.infinity : width,
      height: expand ? double.infinity : height,
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p4,
        vertical: AppSizes.p4,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.r20),
        color: surface,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.05),
            blurRadius: AppSizes.w(10),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppShimmerCircle(size: AppSizes.w(28)),
          SizedBox(height: AppSizes.h(4)),
          AppShimmerLine(width: AppSizes.w(56), height: AppSizes.h(8)),
          SizedBox(height: AppSizes.h(8)),
          AppShimmerLine(width: AppSizes.w(44), height: AppSizes.h(7)),
        ],
      ),
    );

    if (expand) return card;
    return SizedBox(width: width, height: height, child: card);
  }
}

class CategoryListShimmer extends StatelessWidget {
  const CategoryListShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SizedBox(
        height: AppSizes.h(100),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          separatorBuilder: (_, __) => SizedBox(width: AppSizes.p10),
          itemBuilder: (_, __) => const Align(
            alignment: Alignment.center,
            child: CategoryCardShimmer(),
          ),
        ),
      ),
    );
  }
}

class CategoryGridShimmer extends StatelessWidget {
  const CategoryGridShimmer({super.key, this.itemCount = 9});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppSizes.isTablet || AppSizes.isDesktop ? 4 : 3;

    return AppShimmer(
      child: GridView.builder(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h20,
          bottom: AppSizes.h24,
        ),
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSizes.p12,
          mainAxisSpacing: AppSizes.p12,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (_, __) => const CategoryCardShimmer(expand: true),
      ),
    );
  }
}

// ─── Continue learning (matches ContinueLearningCard) ──────────────────────

class ContinueLearningCardShimmer extends StatelessWidget {
  const ContinueLearningCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.r16),
        color: surface,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(14),
            offset: Offset(0, AppSizes.h(4)),
          ),
        ],
      ),
      child: Row(
        children: [
          AppShimmerBox(
            width: AppSizes.w(78),
            height: AppSizes.w(78),
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
          SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppShimmerLine(widthFactor: 0.85, height: 14),
                SizedBox(height: AppSizes.h4),
                const AppShimmerLine(widthFactor: 0.45, height: 12),
                SizedBox(height: AppSizes.h12),
                AppShimmerBox(
                  height: AppSizes.h(5),
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                ),
                SizedBox(height: AppSizes.h6),
                Row(
                  children: [
                    AppShimmerLine(
                      width: AppSizes.w(72),
                      height: AppSizes.h(10),
                    ),
                    const Spacer(),
                    AppShimmerLine(
                      width: AppSizes.w(28),
                      height: AppSizes.h(10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: AppSizes.p10),
          AppShimmerCircle(size: AppSizes.w36),
        ],
      ),
    );
  }
}

// ─── Learning list card (matches LearningCourseCard) ───────────────────────

class LearningCourseCardShimmer extends StatelessWidget {
  const LearningCourseCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      padding: EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(12),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: AppSizes.w(118),
              height: AppSizes.h(100),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppShimmerBox(
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                  ),
                  PositionedDirectional(
                    top: AppSizes.p8,
                    start: AppSizes.p8,
                    child: AppShimmerCircle(size: AppSizes.w(30)),
                  ),
                  PositionedDirectional(
                    start: AppSizes.p8,
                    bottom: AppSizes.p8,
                    child: AppShimmerBox(
                      width: AppSizes.w(56),
                      height: AppSizes.h(20),
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSizes.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmerLine(width: AppSizes.w(64), height: AppSizes.h(12)),
                  SizedBox(height: AppSizes.h8),
                  const AppShimmerLine(widthFactor: 1, height: 14),
                  SizedBox(height: AppSizes.h4),
                  const AppShimmerLine(widthFactor: 0.7, height: 14),
                  const Spacer(),
                  AppShimmerBox(
                    height: AppSizes.h(5),
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                  ),
                  SizedBox(height: AppSizes.h6),
                  AppShimmerLine(width: AppSizes.w(80), height: AppSizes.h(10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LearningListShimmer extends StatelessWidget {
  const LearningListShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h8,
          bottom: AppSizes.h24,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: AppSizes.h12),
        itemBuilder: (_, __) => const LearningCourseCardShimmer(),
      ),
    );
  }
}

// ─── Service card (matches ServiceCard) ────────────────────────────────────

class ServiceCardShimmer extends StatelessWidget {
  const ServiceCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(12),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.15,
            child: AppShimmerBox(
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p12,
              end: AppSizes.p12,
              top: AppSizes.h4,
              bottom: AppSizes.h10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: AppSizes.h(36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppShimmerLine(widthFactor: 1, height: 12),
                      SizedBox(height: AppSizes.h4),
                      const AppShimmerLine(widthFactor: 0.65, height: 12),
                    ],
                  ),
                ),
                SizedBox(height: AppSizes.h4),
                AppShimmerLine(width: AppSizes.w(88), height: AppSizes.h(14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ServicesGridShimmer extends StatelessWidget {
  const ServicesGridShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900 ? 3 : 2;

    return AppShimmer(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p20,
                end: AppSizes.p20,
                top: AppSizes.h20,
                bottom: AppSizes.h16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppShimmerLine(widthFactor: 1, height: 12),
                  SizedBox(height: AppSizes.h6),
                  const AppShimmerLine(widthFactor: 0.7, height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p16,
              end: AppSizes.p16,
              bottom: AppSizes.h24,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, rowIndex) {
                  final start = rowIndex * crossAxisCount;
                  if (start >= itemCount) return null;
                  final end = (start + crossAxisCount).clamp(0, itemCount);
                  final count = end - start;

                  return Padding(
                    padding: EdgeInsets.only(bottom: AppSizes.h12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < crossAxisCount; i++) ...[
                            if (i > 0) SizedBox(width: AppSizes.p12),
                            Expanded(
                              child: i < count
                                  ? const ServiceCardShimmer()
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
                childCount: (itemCount / crossAxisCount).ceil(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Order card (matches OrderCard) ────────────────────────────────────────

class OrderCardShimmer extends StatelessWidget {
  const OrderCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      padding: EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSizes.r24),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(16),
            offset: Offset(0, AppSizes.h(4)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppShimmerBox(
                width: AppSizes.w(64),
                height: AppSizes.h(22),
                borderRadius: BorderRadius.circular(AppSizes.rFull),
              ),
              SizedBox(width: AppSizes.p8),
              AppShimmerBox(
                width: AppSizes.w(72),
                height: AppSizes.h(22),
                borderRadius: BorderRadius.circular(AppSizes.rFull),
              ),
              const Spacer(),
              AppShimmerBox(
                width: AppSizes.w(56),
                height: AppSizes.h(22),
                borderRadius: BorderRadius.circular(AppSizes.rFull),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h16),
          Row(
            children: [
              AppShimmerBox(
                width: AppSizes.w(64),
                height: AppSizes.w(64),
                borderRadius: BorderRadius.circular(AppSizes.r12),
              ),
              SizedBox(width: AppSizes.p12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmerLine(widthFactor: 1, height: 14),
                    SizedBox(height: 6),
                    AppShimmerLine(widthFactor: 0.55, height: 14),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h14),
          AppShimmerBox(
            height: AppSizes.h(40),
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
        ],
      ),
    );
  }
}

class OrdersListShimmer extends StatelessWidget {
  const OrdersListShimmer({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h12,
          bottom: AppSizes.h24,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: AppSizes.h12),
        itemBuilder: (_, __) => const OrderCardShimmer(),
      ),
    );
  }
}

// ─── Notification tile ─────────────────────────────────────────────────────

class NotificationTileShimmer extends StatelessWidget {
  const NotificationTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.h12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmerCircle(size: AppSizes.w(40)),
          SizedBox(width: AppSizes.p12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerLine(widthFactor: 0.7, height: 13),
                SizedBox(height: 6),
                AppShimmerLine(widthFactor: 1, height: 11),
                SizedBox(height: 4),
                AppShimmerLine(widthFactor: 0.85, height: 11),
              ],
            ),
          ),
          SizedBox(width: AppSizes.p8),
          AppShimmerLine(width: AppSizes.w(36), height: AppSizes.h(10)),
        ],
      ),
    );
  }
}

class NotificationsListShimmer extends StatelessWidget {
  const NotificationsListShimmer({super.key, this.itemCount = 8});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (_, __) => const NotificationTileShimmer(),
      ),
    );
  }
}

// ─── Certificate card ──────────────────────────────────────────────────────

class CertificateCardShimmer extends StatelessWidget {
  const CertificateCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.05),
            blurRadius: AppSizes.w(12),
            offset: Offset(0, AppSizes.h(3)),
          ),
        ],
      ),
      child: Row(
        children: [
          AppShimmerBox(
            width: AppSizes.w(64),
            height: AppSizes.w(64),
            borderRadius: BorderRadius.circular(AppSizes.r12),
          ),
          SizedBox(width: AppSizes.p12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerLine(widthFactor: 0.9, height: 14),
                SizedBox(height: 6),
                AppShimmerLine(widthFactor: 0.55, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CertificatesListShimmer extends StatelessWidget {
  const CertificatesListShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: AppSizes.h12),
        itemBuilder: (_, __) => const CertificateCardShimmer(),
      ),
    );
  }
}

// ─── FAQ tile ──────────────────────────────────────────────────────────────

class FaqItemShimmer extends StatelessWidget {
  const FaqItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return Container(
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: context.appColors.divider),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerLine(widthFactor: 1, height: 13),
                SizedBox(height: 6),
                AppShimmerLine(widthFactor: 0.6, height: 13),
              ],
            ),
          ),
          SizedBox(width: AppSizes.p8),
          AppShimmerCircle(size: AppSizes.w(28)),
        ],
      ),
    );
  }
}

class FaqsListShimmer extends StatelessWidget {
  const FaqsListShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h12,
          bottom: AppSizes.h24,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => SizedBox(height: AppSizes.h10),
        itemBuilder: (_, __) => const FaqItemShimmer(),
      ),
    );
  }
}

// ─── Course details ────────────────────────────────────────────────────────

class CourseDetailsShimmer extends StatelessWidget {
  const CourseDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h8,
        ),
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppShimmerBox(
                  borderRadius: BorderRadius.circular(AppSizes.r20),
                ),
                Positioned(
                  top: AppSizes.p10,
                  left: AppSizes.p10,
                  child: Row(
                    children: [
                      AppShimmerCircle(size: AppSizes.w(36)),
                      SizedBox(width: AppSizes.p8),
                      AppShimmerCircle(size: AppSizes.w(36)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h14),
          const AppShimmerLine(widthFactor: 0.92, height: 18),
          SizedBox(height: AppSizes.h6),
          const AppShimmerLine(widthFactor: 0.55, height: 18),
          SizedBox(height: AppSizes.h10),
          Row(
            children: [
              AppShimmerLine(width: AppSizes.w(80), height: AppSizes.h(14)),
              const Spacer(),
              AppShimmerLine(width: AppSizes.w(64), height: AppSizes.h(12)),
            ],
          ),
          SizedBox(height: AppSizes.h14),
          Container(
            padding: EdgeInsets.all(AppSizes.p12),
            decoration: BoxDecoration(
              color: AppShimmer.boneColor(context).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppSizes.r16),
            ),
            child: Row(
              children: [
                AppShimmerCircle(size: AppSizes.w(44)),
                SizedBox(width: AppSizes.p12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppShimmerLine(widthFactor: 0.5, height: 13),
                      SizedBox(height: 6),
                      AppShimmerLine(widthFactor: 0.35, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h16),
          AppShimmerBox(
            height: AppSizes.h(42),
            borderRadius: BorderRadius.circular(AppSizes.rFull),
          ),
          SizedBox(height: AppSizes.h14),
          const AppShimmerLine(widthFactor: 1, height: 12),
          SizedBox(height: AppSizes.h8),
          const AppShimmerLine(widthFactor: 1, height: 12),
          SizedBox(height: AppSizes.h8),
          const AppShimmerLine(widthFactor: 0.8, height: 12),
          SizedBox(height: AppSizes.h8),
          const AppShimmerLine(widthFactor: 0.65, height: 12),
        ],
      ),
    );
  }
}

// ─── Course home ───────────────────────────────────────────────────────────

class CourseHomeShimmer extends StatelessWidget {
  const CourseHomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return AppShimmer(
      child: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        children: [
          Container(
            padding: EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppSizes.r20),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppShimmerLine(widthFactor: 0.9, height: 14),
                      SizedBox(height: 8),
                      AppShimmerLine(widthFactor: 0.55, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: AppSizes.p12),
                AppShimmerCircle(size: AppSizes.w(72)),
              ],
            ),
          ),
          SizedBox(height: AppSizes.h16),
          AppShimmerBox(
            height: AppSizes.h(42),
            borderRadius: BorderRadius.circular(AppSizes.rFull),
          ),
          SizedBox(height: AppSizes.h14),
          for (var i = 0; i < 3; i++) ...[
            Container(
              margin: EdgeInsets.only(bottom: AppSizes.h12),
              padding: EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(AppSizes.r16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppShimmerLine(widthFactor: 0.6, height: 14),
                  SizedBox(height: AppSizes.h12),
                  const AppShimmerLine(widthFactor: 1, height: 12),
                  SizedBox(height: AppSizes.h8),
                  const AppShimmerLine(widthFactor: 0.85, height: 12),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Chat messages ─────────────────────────────────────────────────────────

class ChatMessagesShimmer extends StatelessWidget {
  const ChatMessagesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h20,
          bottom: AppSizes.h8,
        ),
        children: const [
          _ChatBubbleBone(isUser: false, widthFactor: 0.55),
          _ChatBubbleBone(isUser: true, widthFactor: 0.48),
          _ChatBubbleBone(isUser: false, widthFactor: 0.68),
          _ChatBubbleBone(isUser: true, widthFactor: 0.4),
          _ChatBubbleBone(isUser: false, widthFactor: 0.52),
        ],
      ),
    );
  }
}

class _ChatBubbleBone extends StatelessWidget {
  const _ChatBubbleBone({required this.isUser, required this.widthFactor});

  final bool isUser;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSizes.h12),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppShimmerCircle(size: AppSizes.w(28)),
                  SizedBox(width: AppSizes.p8),
                  AppShimmerBox(
                    width: AppSizes.screenWidth * widthFactor,
                    height: AppSizes.h(48),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppSizes.r16),
                      topRight: Radius.circular(AppSizes.r16),
                      bottomLeft: Radius.circular(AppSizes.r(4)),
                      bottomRight: Radius.circular(AppSizes.r16),
                    ),
                  ),
                ],
              ),
            ] else
              AppShimmerBox(
                width: AppSizes.screenWidth * widthFactor,
                height: AppSizes.h(44),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppSizes.r16),
                  topRight: Radius.circular(AppSizes.r16),
                  bottomLeft: Radius.circular(AppSizes.r16),
                  bottomRight: Radius.circular(AppSizes.r(4)),
                ),
              ),
            SizedBox(height: AppSizes.h4),
            AppShimmerLine(width: AppSizes.w(36), height: AppSizes.h(10)),
          ],
        ),
      ),
    );
  }
}

// ─── Legal / paragraph content ─────────────────────────────────────────────

/// Full privacy / terms loading skeleton (scaffold + banner + body lines).
class LegalDocumentShimmer extends StatelessWidget {
  const LegalDocumentShimmer({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return FeatureSheetScaffold(
      title: title,
      backStyle: FeatureBackStyle.navy,
      body: AppShimmer(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            top: AppSizes.h16,
            bottom: AppSizes.h24,
          ),
          children: [
            AppShimmerBox(
              height: AppSizes.h(110),
              borderRadius: BorderRadius.circular(AppSizes.r20),
            ),
            SizedBox(height: AppSizes.h16),
            AppShimmerLine(widthFactor: 0.45, height: AppSizes.h(12)),
            SizedBox(height: AppSizes.h20),
            for (var i = 0; i < 8; i++) ...[
              AppShimmerLine(
                widthFactor: i == 7 ? 0.55 : (i.isEven ? 1.0 : 0.92),
                height: AppSizes.h(12),
              ),
              SizedBox(height: AppSizes.h10),
            ],
            SizedBox(height: AppSizes.h8),
            AppShimmerLine(widthFactor: 0.35, height: AppSizes.h(14)),
            SizedBox(height: AppSizes.h10),
            for (var i = 0; i < 5; i++) ...[
              AppShimmerLine(
                widthFactor: i == 4 ? 0.6 : 0.95,
                height: AppSizes.h(12),
              ),
              SizedBox(height: AppSizes.h10),
            ],
          ],
        ),
      ),
    );
  }
}

class ParagraphContentShimmer extends StatelessWidget {
  const ParagraphContentShimmer({super.key, this.lines = 10});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsetsDirectional.all(AppSizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines; i++) ...[
              AppShimmerLine(
                widthFactor: i == lines - 1 ? 0.55 : (i.isEven ? 1.0 : 0.92),
                height: 12,
              ),
              SizedBox(height: AppSizes.h10),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Referral / simple form detail ─────────────────────────────────────────

class ReferralPageShimmer extends StatelessWidget {
  const ReferralPageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsetsDirectional.all(AppSizes.p16),
        child: Column(
          children: [
            AppShimmerCircle(size: AppSizes.w(96)),
            SizedBox(height: AppSizes.h20),
            const AppShimmerLine(widthFactor: 0.7, height: 16),
            SizedBox(height: AppSizes.h10),
            const AppShimmerLine(widthFactor: 0.9, height: 12),
            SizedBox(height: AppSizes.h8),
            const AppShimmerLine(widthFactor: 0.8, height: 12),
            SizedBox(height: AppSizes.h24),
            AppShimmerBox(
              height: AppSizes.h(52),
              borderRadius: BorderRadius.circular(AppSizes.r16),
            ),
            SizedBox(height: AppSizes.h16),
            AppShimmerBox(
              height: AppSizes.h(48),
              borderRadius: BorderRadius.circular(AppSizes.r12),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Quiz intro / assignment / lesson placeholders ─────────────────────────

class DetailPageShimmer extends StatelessWidget {
  const DetailPageShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Padding(
        padding: EdgeInsetsDirectional.all(AppSizes.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: AppShimmerBox(
                borderRadius: BorderRadius.circular(AppSizes.r16),
              ),
            ),
            SizedBox(height: AppSizes.h16),
            const AppShimmerLine(widthFactor: 0.8, height: 18),
            SizedBox(height: AppSizes.h10),
            const AppShimmerLine(widthFactor: 1, height: 12),
            SizedBox(height: AppSizes.h8),
            const AppShimmerLine(widthFactor: 1, height: 12),
            SizedBox(height: AppSizes.h8),
            const AppShimmerLine(widthFactor: 0.65, height: 12),
            SizedBox(height: AppSizes.h24),
            AppShimmerBox(
              height: AppSizes.h(48),
              borderRadius: BorderRadius.circular(AppSizes.r12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner carousel skeleton — matches [HomeBannerCarousel] layout.
class HomeBannerShimmer extends StatelessWidget {
  const HomeBannerShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final sheet = isDark ? ColorsManager.sheetDark : ColorsManager.white;
    final bannerHeight = AppSizes.h(176);
    final cardRadius = AppSizes.r24;

    return ClipPath(
      clipper: HomeSheetTopClipper(),
      child: ColoredBox(
        color: sheet,
        child: AppShimmer(
          child: Column(
            children: [
              SizedBox(height: AppSizes.h14),
              SizedBox(
                height: bannerHeight,
                child: Padding(
                  // Mimic viewportFraction ~0.88 side peeks.
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.w(22)),
                  child: AppShimmerBox(
                    width: double.infinity,
                    height: bannerHeight,
                    borderRadius: BorderRadius.circular(cardRadius),
                  ),
                ),
              ),
              SizedBox(height: AppSizes.h12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppShimmerBox(
                    width: AppSizes.w(22),
                    height: AppSizes.w(8),
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                  ),
                  SizedBox(width: AppSizes.p8),
                  AppShimmerBox(
                    width: AppSizes.w(8),
                    height: AppSizes.w(8),
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                  ),
                  SizedBox(width: AppSizes.p8),
                  AppShimmerBox(
                    width: AppSizes.w(8),
                    height: AppSizes.w(8),
                    borderRadius: BorderRadius.circular(AppSizes.rFull),
                  ),
                ],
              ),
              SizedBox(height: AppSizes.h8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home body content skeletons (categories + course grids).
class HomeContentShimmer extends StatelessWidget {
  const HomeContentShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = AppSizes.isTablet || AppSizes.isDesktop ? 3 : 2;
    final aspect = AppSizes.isMobile ? 0.70 : 0.76;

    return AppShimmer(
      child: Column(
        children: [
          const ContinueLearningCardShimmer(),
          SizedBox(height: AppSizes.h22),
          SizedBox(
            height: AppSizes.h(100),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (_, __) => SizedBox(width: AppSizes.p10),
              itemBuilder: (_, __) => const Align(
                alignment: Alignment.center,
                child: CategoryCardShimmer(),
              ),
            ),
          ),
          SizedBox(height: AppSizes.h22),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: AppSizes.p12,
              mainAxisSpacing: AppSizes.p12,
              childAspectRatio: aspect,
            ),
            itemBuilder: (_, __) => const CourseGridCardShimmer(),
          ),
          SizedBox(height: AppSizes.h22),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: AppSizes.p12,
              mainAxisSpacing: AppSizes.p12,
              childAspectRatio: aspect,
            ),
            itemBuilder: (_, __) => const CourseGridCardShimmer(),
          ),
        ],
      ),
    );
  }
}

/// Payment details block used while settings load on order summary.
class PaymentDetailsShimmer extends StatelessWidget {
  const PaymentDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return AppShimmer(
      child: Container(
        padding: EdgeInsets.all(AppSizes.p16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(AppSizes.r16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppShimmerLine(widthFactor: 0.45, height: 14),
            SizedBox(height: AppSizes.h14),
            for (var i = 0; i < 3; i++) ...[
              const AppShimmerLine(widthFactor: 0.35, height: 11),
              SizedBox(height: AppSizes.h6),
              const AppShimmerLine(widthFactor: 0.8, height: 13),
              SizedBox(height: AppSizes.h12),
            ],
            AppShimmerBox(
              height: AppSizes.h(44),
              borderRadius: BorderRadius.circular(AppSizes.r12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contact channel cards skeleton.
class ContactUsShimmer extends StatelessWidget {
  const ContactUsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surface = isDark ? context.appColors.surface : ColorsManager.white;

    return AppShimmer(
      child: ListView(
        padding: EdgeInsetsDirectional.all(AppSizes.p16),
        children: [
          AppShimmerBox(
            height: AppSizes.h(72),
            borderRadius: BorderRadius.circular(AppSizes.r16),
          ),
          SizedBox(height: AppSizes.h16),
          for (var i = 0; i < 3; i++) ...[
            Container(
              margin: EdgeInsets.only(bottom: AppSizes.h12),
              padding: EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(AppSizes.r16),
              ),
              child: Row(
                children: [
                  AppShimmerCircle(size: AppSizes.w(44)),
                  SizedBox(width: AppSizes.p12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppShimmerLine(widthFactor: 0.5, height: 13),
                        SizedBox(height: 6),
                        AppShimmerLine(widthFactor: 0.7, height: 11),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

