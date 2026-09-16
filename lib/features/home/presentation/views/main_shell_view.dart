import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/user_avatar.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:elite_academy/features/home/presentation/views/home_view.dart';
import 'package:elite_academy/features/notifications/presentation/notification_router.dart';
import 'package:elite_academy/features/home/presentation/views/shell_tab_navigator.dart';
import 'package:elite_academy/features/learning/presentation/views/learning_view.dart';
import 'package:elite_academy/features/orders/presentation/views/orders_view.dart';
import 'package:elite_academy/features/profile/presentation/views/profile_view.dart';
import 'package:elite_academy/features/services/presentation/views/services_view.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  late int _index = widget.initialTab.clamp(0, 4);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(NotificationRouter.onShellReady());
    });
  }

  @override
  void dispose() {
    NotificationRouter.onShellDisposed();
    super.dispose();
  }

  static const _protectedTabs = <int, AuthPromptReason>{
    1: AuthPromptReason.learning,
    3: AuthPromptReason.orders,
    4: AuthPromptReason.profile,
  };

  Future<void> _setTab(int index) async {
    if (index < 0 || index == _index) return;

    final reason = _protectedTabs[index];
    if (reason != null) {
      final ok = await AuthRequiredAction.ensure(context, reason: reason);
      if (!ok || !mounted) return;
    }

    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg =
        isDark ? ColorsManager.backgroundDark : ColorsManager.background;

    return ShellTabNavigator(
      goToTab: (index) {
        _setTab(index);
      },
      child: Scaffold(
        backgroundColor: pageBg,
        body: BlocBuilder<SessionCubit, SessionState>(
          buildWhen: (prev, next) =>
              prev.canUseStudentApis != next.canUseStudentApis,
          builder: (context, session) {
            final student = session.canUseStudentApis;
            // Keep guest on a public tab if session dropped student access.
            final safeIndex =
                (!student && _protectedTabs.containsKey(_index)) ? 0 : _index;
            if (safeIndex != _index) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _index = safeIndex);
              });
            }

            return IndexedStack(
              index: safeIndex,
              children: [
                HomeView(
                  key: ValueKey<String>(
                    student
                        ? 'student-${session.user?.id ?? 'pending'}'
                        : 'guest',
                  ),
                ),
                student ? const LearningView() : const SizedBox.shrink(),
                const ServicesView(),
                student ? const OrdersView() : const SizedBox.shrink(),
                student ? const ProfileView() : const SizedBox.shrink(),
              ],
            );
          },
        ),
        bottomNavigationBar: HomeBottomNav(
          currentIndex: _index,
          onChanged: _setTab,
        ),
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
                    ? BlocBuilder<SessionCubit, SessionState>(
                        builder: (context, session) {
                          final name = session.displayName.isNotEmpty
                              ? session.displayName
                              : 'home_guest_name'.tr();
                          return UserAvatar(
                            name: name,
                            imageUrl: session.avatarUrl,
                            size: AppSizes.w(22),
                          );
                        },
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
