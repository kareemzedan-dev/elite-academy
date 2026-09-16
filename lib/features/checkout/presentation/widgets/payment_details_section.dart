import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/info_note_bubble.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';

class PaymentDetailsSection extends StatelessWidget {
  const PaymentDetailsSection({
    super.key,
    required this.payment,
    this.selectedMethod = PaymentMethod.bank,
    this.onMethodChanged,
    this.showMethodPicker = false,
    this.ways = const [],
    this.selectedWayId,
    this.onWayChanged,
  });

  final PaymentInfo payment;
  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod>? onMethodChanged;
  final bool showMethodPicker;
  final List<PaymentWay> ways;
  final String? selectedWayId;
  final ValueChanged<String>? onWayChanged;

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('order_summary_copied')),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  PaymentWay? get _selectedWay {
    if (ways.isEmpty) return null;
    final id = selectedWayId;
    if (id == null) return ways.first;
    for (final way in ways) {
      if (way.id == id) return way;
    }
    return ways.first;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? colors.surface : ColorsManager.lightGray;
    final selected = _selectedWay;
    final showPicker = ways.length > 1 || (showMethodPicker && ways.isEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('order_summary_payment_details'),
          style: StylesManager.languageLabel(colors.onSurface).copyWith(
            fontSize: AppSizes.sp15,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSizes.h12),
        if (showPicker && ways.isNotEmpty) ...[
          Wrap(
            spacing: AppSizes.p8,
            runSpacing: AppSizes.h8,
            children: [
              for (final way in ways)
                _PaymentMethodChip(
                  label: way.isRawTitle
                      ? way.titleKey
                      : context.displayText(way.titleKey),
                  selected: way.id == (selected?.id ?? selectedWayId),
                  leading: _chipLeading(way.type, way.id == selected?.id),
                  onTap: () => onWayChanged?.call(way.id),
                ),
            ],
          ),
          SizedBox(height: AppSizes.h12),
        ] else if (showPicker) ...[
          Wrap(
            spacing: AppSizes.p8,
            runSpacing: AppSizes.h8,
            children: [
              _PaymentMethodChip(
                label: context.displayText('payment_method_bank'),
                selected: selectedMethod == PaymentMethod.bank,
                leading: _chipLeading(
                  PaymentMethod.bank,
                  selectedMethod == PaymentMethod.bank,
                ),
                onTap: () => onMethodChanged?.call(PaymentMethod.bank),
              ),
              _PaymentMethodChip(
                label: context.displayText('payment_method_zain'),
                selected: selectedMethod == PaymentMethod.zainCash,
                leading: _chipLeading(
                  PaymentMethod.zainCash,
                  selectedMethod == PaymentMethod.zainCash,
                ),
                onTap: () => onMethodChanged?.call(PaymentMethod.zainCash),
              ),
              _PaymentMethodChip(
                label: context.displayText('payment_method_cliq'),
                selected: selectedMethod == PaymentMethod.cliq,
                leading: _chipLeading(
                  PaymentMethod.cliq,
                  selectedMethod == PaymentMethod.cliq,
                ),
                onTap: () => onMethodChanged?.call(PaymentMethod.cliq),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h12),
        ],
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSizes.p14),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppSizes.r16),
          ),
          child: Column(
            children: [
              if (selected != null && selected.rows.isNotEmpty)
                for (var i = 0; i < selected.rows.length; i++) ...[
                  if (i > 0) SizedBox(height: AppSizes.h14),
                  CopyableInfoRow(
                    label: selected.rows[i].isRawLabel
                        ? selected.rows[i].labelKey
                        : context.tr(selected.rows[i].labelKey),
                    value: selected.rows[i].value,
                    onCopy: () => _copy(context, selected.rows[i].value),
                  ),
                ]
              else if (selectedMethod == PaymentMethod.bank ||
                  ways.isEmpty && selected == null)
                ..._legacyBankRows(context)
              else
                Text(
                  context.tr(
                    selectedMethod == PaymentMethod.zainCash
                        ? 'payment_method_zain_note'
                        : 'payment_method_cliq_note',
                  ),
                  textAlign: TextAlign.center,
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(
                    fontSize: AppSizes.sp13,
                    height: 1.45,
                  ),
                ),
              SizedBox(height: AppSizes.h14),
              InfoNoteBubble(
                text: context.tr('order_summary_payment_note'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _legacyBankRows(BuildContext context) {
    final rows = <Widget>[];
    void addRow(String label, String value) {
      if (value.trim().isEmpty) return;
      if (rows.isNotEmpty) rows.add(SizedBox(height: AppSizes.h14));
      rows.add(
        CopyableInfoRow(
          label: label,
          value: value,
          onCopy: () => _copy(context, value),
        ),
      );
    }

    addRow(
      context.tr('order_summary_bank_name'),
      context.displayText(payment.bankNameKey),
    );
    addRow(context.tr('order_summary_iban'), payment.iban);
    addRow(
      context.tr('order_summary_beneficiary'),
      context.displayText(payment.beneficiaryKey),
    );
    return rows;
  }

  Widget _chipLeading(PaymentMethod type, bool selected) {
    switch (type) {
      case PaymentMethod.bank:
        return Icon(
          Icons.account_balance_rounded,
          size: AppSizes.sp16,
          color: selected ? ColorsManager.white : const Color(0xFF898A8A),
        );
      case PaymentMethod.zainCash:
        return ClipOval(
          child: Image.asset(
            AssetsManager.zainLogo,
            width: AppSizes.sp16,
            height: AppSizes.sp16,
            fit: BoxFit.cover,
            matchTextDirection: false,
          ),
        );
      case PaymentMethod.cliq:
        return ClipOval(
          child: Image.asset(
            AssetsManager.cliqLogo,
            width: AppSizes.sp16,
            height: AppSizes.sp16,
            fit: BoxFit.cover,
            matchTextDirection: false,
          ),
        );
    }
  }
}

class _PaymentMethodChip extends StatelessWidget {
  const _PaymentMethodChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: selected ? ColorsManager.otpActiveBorder : colors.sheet,
      borderRadius: BorderRadius.circular(AppSizes.r12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.r12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.p8,
            vertical: AppSizes.h10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r12),
            border: Border.all(
              color: selected ? ColorsManager.otpActiveBorder : colors.divider,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: AppSizes.p4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesManager.subtitleRegular(
                    selected ? ColorsManager.white : colors.onSurface,
                  ).copyWith(
                    fontSize: AppSizes.sp11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CopyableInfoRow extends StatelessWidget {
  const CopyableInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: StylesManager.subtitleRegular(colors.subtitle)
                    .copyWith(fontSize: AppSizes.sp12),
              ),
              SizedBox(height: AppSizes.h4),
              Text(
                value,
                style: StylesManager.languageLabel(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSizes.p8),
        InkWell(
          onTap: onCopy,
          borderRadius: BorderRadius.circular(AppSizes.r8),
          child: Padding(
            padding: EdgeInsets.all(AppSizes.p4),
            child: AppAssetIcon(
              AssetsManager.copyIcon,
              size: AppSizes.sp20,
              color: colors.subtitle,
            ),
          ),
        ),
      ],
    );
  }
}
