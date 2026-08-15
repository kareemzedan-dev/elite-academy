import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';

class LessonPlayerNavBar extends StatelessWidget {
  const LessonPlayerNavBar({
    super.key,
    required this.onNext,
    required this.onPrevious,
  });

  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  Widget build(BuildContext context) {
    // Row order: previous then next.
    // RTL → Next on the left (wide, ← arrow), Previous on the right.
    // LTR → Previous on the left, Next on the right (→ arrow).
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          bottom: AppSizes.h12,
          top: AppSizes.h8,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: SecondaryButton(
                label: context.tr('lesson_player_previous'),
                onPressed: onPrevious,
              ),
            ),
            SizedBox(width: AppSizes.p10),
            Expanded(
              flex: 3,
              child: PrimaryButton(
                label: context.tr('lesson_player_next'),
                showForwardIcon: true,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
