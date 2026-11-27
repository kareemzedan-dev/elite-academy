import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';

/// Shared multiline draft field + limit hint + action button used by Notes / Q&A.
///
/// Text lives only in this State so parent Cubit/video rebuilds cannot reset
/// the field or steal keyboard focus after every character.
class LessonDraftComposer extends StatefulWidget {
  const LessonDraftComposer({
    super.key,
    required this.hint,
    required this.limitLabel,
    required this.actionLabel,
    required this.onSubmit,
    this.enabled = true,
    this.actionWidth,
  });

  final String hint;
  final String limitLabel;
  final String actionLabel;
  final Future<bool> Function(String text) onSubmit;
  final bool enabled;
  final double? actionWidth;

  @override
  State<LessonDraftComposer> createState() => _LessonDraftComposerState();
}

class _LessonDraftComposerState extends State<LessonDraftComposer> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  var _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    final text = _controller.text.trim();
    return widget.enabled &&
        !_submitting &&
        text.isNotEmpty &&
        text.length <= 1000;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final text = _controller.text.trim();
    setState(() => _submitting = true);
    final ok = await widget.onSubmit(text);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      _controller.clear();
      _focusNode.requestFocus();
    }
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
            focusNode: _focusNode,
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            enabled: widget.enabled && !_submitting,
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
                isLoading: _submitting,
                onPressed: _canSubmit ? _submit : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
