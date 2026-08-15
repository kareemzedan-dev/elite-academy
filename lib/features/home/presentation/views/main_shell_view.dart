import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/features/home/presentation/views/home_view.dart';
import 'package:elite_academy/features/learning/presentation/views/learning_view.dart';
import 'package:elite_academy/features/orders/presentation/views/orders_view.dart';
import 'package:elite_academy/features/profile/presentation/views/profile_view.dart';
import 'package:elite_academy/features/services/presentation/views/services_view.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return Scaffold(
      backgroundColor: pageBg,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeView(),
          LearningView(),
          ServicesView(),
          OrdersView(),
          ProfileView(),
        ],
      ),
      bottomNavigationBar: HomeBottomNav(
        currentIndex: _index,
        onChanged: (value) => setState(() => _index = value),
      ),
    );
  }
}

class HomeBottomNav extends StatelessWidget {
  const HomeBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? ColorsManager.surfaceDark : ColorsManager.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r24)),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.08),
            blurRadius: AppSizes.w(18),
            offset: Offset(0, -AppSizes.h(4)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.h(72),
          child: Row(
            children: [
              _NavItem(
                index: 0,
                currentIndex: currentIndex,
                labelKey: 'home_nav_home',
                iconAsset: AssetsManager.homeIcon,
                onTap: onChanged,
              ),
              _NavItem(
                index: 1,
                currentIndex: currentIndex,
                labelKey: 'home_nav_learning',
                iconAsset: AssetsManager.playIcon,
                onTap: onChanged,
              ),
              _NavItem(
                index: 2,
                currentIndex: currentIndex,
                labelKey: 'home_nav_services',
                iconAsset: AssetsManager.briefcaseIcon,
                onTap: onChanged,
              ),
              _NavItem(
                index: 3,
                currentIndex: currentIndex,
                labelKey: 'home_nav_orders',
                iconAsset: AssetsManager.checklistIcon,
                onTap: onChanged,
              ),
              _NavItem(
                index: 4,
                currentIndex: currentIndex,
                labelKey: 'home_nav_account',
                iconAsset: AssetsManager.profileIcon,
                onTap: onChanged,
                useAvatar: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.labelKey,
    required this.iconAsset,
    required this.onTap,
    this.useAvatar = false,
  });

  final int index;
  final int currentIndex;
  final String labelKey;
  final String iconAsset;
  final ValueChanged<int> onTap;
  final bool useAvatar;

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    const inactive = Color(0xFF898A8A);
    final color = isActive ? ColorsManager.primary : inactive;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            if (isActive) ...[
              // Cream spotlight beam (narrow at bar, wider below).
              Positioned(
                top: AppSizes.h(3),
                left: 0,
                right: 0,
                bottom: 0,
                child: CustomPaint(
                  painter: _NavActiveLightPainter(
                    color: ColorsManager.otpActiveFill,
                  ),
                ),
              ),
              // Gold bar from asset.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    AssetsManager.navActiveIndicator,
                    width: AppSizes.w(40),
                    height: AppSizes.h(5),
                    fit: BoxFit.fill,
                    matchTextDirection: false,
                  ),
                ),
              ),
            ],
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: AppSizes.h6),
                useAvatar
                    ? CircleAvatar(
                        radius: AppSizes.w(11),
                        backgroundImage:
                            const AssetImage(AssetsManager.avatar),
                      )
                    : AppAssetIcon(
                        iconAsset,
                        size: AppSizes.iconAction,
                        color: color,
                      ),
                SizedBox(height: AppSizes.h4),
                Text(
                  labelKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(color).copyWith(
                    fontSize: AppSizes.sp11,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Trapezoid cream light: narrow under the gold bar, wider toward the bottom.
class _NavActiveLightPainter extends CustomPainter {
  const _NavActiveLightPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final topWidth = AppSizes.w(40);
    final topLeft = (size.width - topWidth) / 2;
    final path = Path()
      ..moveTo(topLeft, 0)
      ..lineTo(topLeft + topWidth, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.98),
          color.withValues(alpha: 0.55),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _NavActiveLightPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
