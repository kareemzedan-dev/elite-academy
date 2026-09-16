import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/security/app_startup_security.dart';
import 'package:elite_academy/core/security/device_security_service.dart';
import 'package:elite_academy/core/security/virtual_device_blocked_view.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/developed_by_link.dart';
import 'package:elite_academy/features/splash/presentation/cubits/splash_cubit.dart';
import 'package:elite_academy/features/splash/presentation/cubits/splash_state.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key, this.onFinished});

  static const String routeName = '/splash';

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(onFinished: onFinished),
      child: const _SplashBody(),
    );
  }
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with SingleTickerProviderStateMixin {
  static const Color _splashNavy = Color(0xFF1A293E);
  static const Color _progressGold = Color(0xFFC9A04E);
  static const Duration _loadDuration = Duration(milliseconds: 2800);

  late final AnimationController _controller;
  Future<void>? _securityFuture;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    // Paint Splash first, then run security on the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _securityFuture = AppStartupSecurity.ensureInitialized();
    });

    _controller = AnimationController(vsync: this, duration: _loadDuration)
      ..addListener(_onTick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _onSplashAnimationCompleted();
        }
      })
      ..forward();
  }

  Future<void> _onSplashAnimationCompleted() async {
    if (_finishing) return;
    _finishing = true;

    try {
      await (_securityFuture ?? AppStartupSecurity.ensureInitialized());
    } catch (error, stack) {
      debugPrint('[Splash] security init error: $error\n$stack');
    }

    if (!mounted) return;

    if (DeviceSecurityService.instance.isVirtualDevice) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const VirtualDeviceBlockedView(),
        ),
        (_) => false,
      );
      return;
    }

    context.read<SplashCubit>().complete();
  }

  void _onTick() {
    if (!mounted) return;
    context.read<SplashCubit>().updateProgress(
          Curves.easeInOut.transform(_controller.value),
        );
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final logoWidth = AppSizes.w(340);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _splashNavy,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _splashNavy,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              AssetsManager.splashBackground,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              matchTextDirection: false,
            ),
            // Soft glass wash over the photo only — does not alter the asset.
            const _SoftGlassOverlay(),
            // Logo overlaid on the wreath / ring area of the photo.
            Align(
              alignment: const Alignment(0, 0.08),
              child: Image.asset(
                AssetsManager.splashLogoMark,
                width: logoWidth,
                fit: BoxFit.contain,
                matchTextDirection: false,
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.p24,
                    0,
                    AppSizes.p24,
                    AppSizes.h12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BlocBuilder<SplashCubit, SplashState>(
                        builder: (context, state) {
                          return _SplashProgress(
                            progress: state.progress,
                            percent: state.progressPercent,
                            gold: _progressGold,
                          );
                        },
                      ),
                      SizedBox(height: AppSizes.h24),
                      const _DevelopedByChip(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Even, low-opacity glass wash. Sits on the photo; no graphics or text.
class _SoftGlassOverlay extends StatelessWidget {
  const _SoftGlassOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 0.9, sigmaY: 0.9),
              child: SizedBox.expand(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.055),
                        Colors.white.withValues(alpha: 0.018),
                        const Color(0xFF1A293E).withValues(alpha: 0.04),
                        Colors.white.withValues(alpha: 0.03),
                      ],
                      stops: const [0.0, 0.35, 0.7, 1.0],
                    ),
                  ),
                ),
              ),
            ),
        ),
      ),
    );
  }
}

class _SplashProgress extends StatelessWidget {
  const _SplashProgress({
    required this.progress,
    required this.percent,
    required this.gold,
  });

  final double progress;
  final int percent;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              'splash_loading'.tr(),
              style: StylesManager.subtitleRegular(ColorsManager.white).copyWith(
                fontSize: AppSizes.sp12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              '$percent%',
              style: StylesManager.subtitleRegular(ColorsManager.white).copyWith(
                fontSize: AppSizes.sp12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSizes.h8),
        Container(
          height: AppSizes.h(10),
          decoration: BoxDecoration(
            color: ColorsManager.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            border: Border.all(
              color: gold.withValues(alpha: 0.85),
              width: AppSizes.w(1),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Grow from reading start: left in LTR, right in RTL.
              final fillWidth = constraints.maxWidth * clamped;
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: fillWidth,
                  height: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(AppSizes.rFull),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DevelopedByChip extends StatelessWidget {
  const _DevelopedByChip();

  @override
  Widget build(BuildContext context) {
    return DevelopedByLink(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF121820).withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(AppSizes.rFull),
          border: Border.all(
            color: ColorsManager.white.withValues(alpha: 0.55),
            width: AppSizes.w(1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'profile_developed_by'.tr(),
              style: StylesManager.subtitleRegular(ColorsManager.white).copyWith(
                fontSize: AppSizes.sp12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: AppSizes.p10),
            AppAssetIcon(
              AssetsManager.biznaLogo,
              size: AppSizes.w(30),
            ),
          ],
        ),
      ),
    );
  }
}
