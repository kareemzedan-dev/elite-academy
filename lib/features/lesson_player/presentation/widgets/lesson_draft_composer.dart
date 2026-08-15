import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';

/// Shared multiline draft field + limit hint + action button used by Notes / Q&A.
class LessonDraftComposer extends StatefulWidget {
  const LessonDraftComposer({
    super.key,
    required this.hint,
    required this.limitLabel,
    required this.actionLabel,
    required this.draft,
    required this.onDraftChanged,
    required this.onSubmit,
    required this.canSubmit,
    this.actionWidth,
  });

  final String hint;
  final String limitLabel;
  final String actionLabel;
  final String draft;
  final ValueChanged<String> onDraftChanged;
  final VoidCallback onSubmit;
  final bool canSubmit;
  final double? actionWidth;

  @override
  State<LessonDraftComposer> createState() => _LessonDraftComposerState();
}

class _LessonDraftComposerState extends State<LessonDraftComposer> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.draft);
  }

  @override
  void didUpdateWidget(covariant LessonDraftComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.draft != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.draft,
        selection: TextSelection.collapsed(offset: widget.draft.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.05),
            blurRadius: AppSizes.w(10),
            offset: Offset(0, AppSizes.h(2)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            onChanged: widget.onDraftChanged,
            style: StylesManager.subtitleRegular(colors.onSurface)
                .copyWith(fontSize: AppSizes.sp13),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp13),
              counterText: '',
              filled: true,
              fillColor:
                  isDark ? colors.scaffoldBackground : ColorsManager.fieldFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                borderSide: BorderSide(color: colors.tileBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                borderSide: BorderSide(color: colors.tileBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.r12),
                borderSide: const BorderSide(color: ColorsManager.primary),
              ),
              contentPadding: EdgeInsets.all(AppSizes.p12),
            ),
          ),
          SizedBox(height: AppSizes.h6),
          Text(
            widget.limitLabel,
            style: StylesManager.subtitleRegular(colors.subtitle)
                .copyWith(fontSize: AppSizes.sp11),
          ),
          SizedBox(height: AppSizes.h12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: widget.actionWidth,
              child: PrimaryButton(
                label: widget.actionLabel,
                onPressed: widget.canSubmit ? widget.onSubmit : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
