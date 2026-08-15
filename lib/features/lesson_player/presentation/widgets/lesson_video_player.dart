import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';

class LessonVideoPlayer extends StatelessWidget {
  const LessonVideoPlayer({
    super.key,
    required this.thumbnailAsset,
    required this.isPlaying,
    required this.progress,
    required this.positionLabel,
    required this.durationLabel,
    required this.onBack,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onSkipBack,
    required this.onSkipForward,
  });

  final String thumbnailAsset;
  final bool isPlaying;
  final double progress;
  final String positionLabel;
  final String durationLabel;
  final VoidCallback onBack;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onSkipBack;
  final VoidCallback onSkipForward;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.r20),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              thumbnailAsset,
              fit: BoxFit.cover,
              matchTextDirection: false,
              width: double.infinity,
              height: double.infinity,
            ),
            Container(color: ColorsManager.black.withValues(alpha: 0.28)),
            PositionedDirectional(
              top: AppSizes.p12,
              start: AppSizes.p12,
              child: Material(
                color: ColorsManager.black.withValues(alpha: 0.45),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: SizedBox(
                    width: AppSizes.w(36),
                    height: AppSizes.w(36),
                    child: AppBackIcon(
                      color: ColorsManager.white,
                      size: AppSizes.sp20,
                    ),
                  ),
                ),
              ),
            ),
            // Media transport controls stay LTR (times + skip order).
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SkipButton(
                      asset: AssetsManager.skip15BackIcon,
                      onTap: onSkipBack,
                    ),
                    SizedBox(width: AppSizes.p24),
                    InkWell(
                      onTap: onTogglePlay,
                      customBorder: const CircleBorder(),
                      child: isPlaying
                          ? AppIcon(
                              Icons.pause_rounded,
                              size: AppSizes.w(48),
                              color: ColorsManager.white,
                            )
                          : SvgPicture.asset(
                              AssetsManager.playFillMingcute,
                              width: AppSizes.w(48),
                              height: AppSizes.w(48),
                              matchTextDirection: false,
                            ),
                    ),
                    SizedBox(width: AppSizes.p24),
                    _SkipButton(
                      asset: AssetsManager.skip15ForwardIcon,
                      onTap: onSkipForward,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSizes.p12,
              right: AppSizes.p12,
              bottom: AppSizes.p10,
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Row(
                  children: [
                    Text(
                      positionLabel,
                      style: StylesManager.subtitleRegular(ColorsManager.white)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: AppSizes.h(3),
                          thumbShape: RoundSliderThumbShape(
                            enabledThumbRadius: AppSizes.w(5),
                          ),
                          overlayShape: RoundSliderOverlayShape(
                            overlayRadius: AppSizes.w(10),
                          ),
                          activeTrackColor: ColorsManager.white,
                          inactiveTrackColor:
                              ColorsManager.white.withValues(alpha: 0.35),
                          thumbColor: ColorsManager.white,
                        ),
                        child: Slider(
                          value: progress.clamp(0.0, 1.0),
                          onChanged: onSeek,
                        ),
                      ),
                    ),
                    Text(
                      durationLabel,
                      style: StylesManager.subtitleRegular(ColorsManager.white)
                          .copyWith(fontSize: AppSizes.sp11),
                    ),
                    SizedBox(width: AppSizes.p8),
                    SvgPicture.asset(
                      AssetsManager.fullscreenIcon,
                      width: AppSizes.sp16,
                      height: AppSizes.sp16,
                      matchTextDirection: false,
                      colorFilter: const ColorFilter.mode(
                        ColorsManager.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.asset, required this.onTap});

  final String asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SvgPicture.asset(
        asset,
        width: AppSizes.w(40),
        height: AppSizes.w(40),
        matchTextDirection: false,
      ),
    );
  }
}
