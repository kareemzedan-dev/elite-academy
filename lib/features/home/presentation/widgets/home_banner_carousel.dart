import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_sheet_top_clipper.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.banners,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> banners;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    // < 1 so left/right slides peek (those are other banners, not gaps).
    _controller = PageController(
      viewportFraction: 0.88,
      initialPage: widget.currentIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
        child: Column(
          children: [
            SizedBox(height: AppSizes.h14),
            SizedBox(
              height: bannerHeight,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.banners.length,
                onPageChanged: widget.onPageChanged,
                padEnds: true,
                itemBuilder: (context, index) {
                  final isActive = index == widget.currentIndex;
                  return AnimatedScale(
                    scale: isActive ? 1.0 : 0.96,
                    duration: const Duration(milliseconds: 220),
                    child: Padding(
                      // Tight spacing so neighboring rounded banners peek.
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.p4),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(cardRadius),
                        child: Image.asset(
                          widget.banners[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: bannerHeight,
                          matchTextDirection: false,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: AppSizes.h12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.banners.length, (index) {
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
