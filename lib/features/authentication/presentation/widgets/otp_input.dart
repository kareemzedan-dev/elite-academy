import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.length,
    required this.onCompleted,
    this.onChanged,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _nodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      final chars = value.replaceAll(RegExp(r'\D'), '').split('');
      for (var i = 0; i < chars.length && index + i < widget.length; i++) {
        _controllers[index + i].text = chars[i];
      }
      final next = (index + chars.length).clamp(0, widget.length - 1);
      _nodes[next].requestFocus();
    } else if (value.isNotEmpty && index < widget.length - 1) {
      _nodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }

    final code = _code;
    widget.onChanged?.call(code);
    if (code.length == widget.length) {
      widget.onCompleted(code);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Digits always LTR — do not mirror boxes in Arabic.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(widget.length, (index) {
          final hasValue = _controllers[index].text.isNotEmpty;
          return _OtpBox(
            controller: _controllers[index],
            focusNode: _nodes[index],
            hasValue: hasValue,
            onChanged: (value) => _onChanged(index, value),
          );
        }),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasValue,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final size = AppSizes.w(48);

    return SizedBox(
      width: size,
      height: size,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: StylesManager.languageLabel(
          hasValue ? ColorsManager.otpActiveBorder : colors.onSurface,
        ).copyWith(
          fontWeight: FontWeight.w700,
          fontSize: AppSizes.sp18,
        ),
        onChanged: onChanged,
        decoration: InputDecoration(
          counterText: '',
          hintText: hasValue ? null : '-',
          hintStyle: StylesManager.subtitleRegular(colors.subtitle).copyWith(
            fontSize: AppSizes.sp18,
            fontWeight: FontWeight.w600,
          ),
          filled: true,
          fillColor: hasValue
              ? ColorsManager.otpActiveFill
              : (context.isDarkMode
                  ? ColorsManager.fieldFillDark
                  : ColorsManager.fieldFill),
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            borderSide: BorderSide(
              color: hasValue
                  ? ColorsManager.otpActiveBorder
                  : colors.divider,
              width: AppSizes.w(1.2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.rFull),
            borderSide: BorderSide(
              color: ColorsManager.otpActiveBorder,
              width: AppSizes.w(1.5),
            ),
          ),
        ),
      ),
    );
  }
}
