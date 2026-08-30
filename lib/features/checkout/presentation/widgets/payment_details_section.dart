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
  });

  final PaymentInfo payment;
  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod>? onMethodChanged;
  final bool showMethodPicker;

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

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fill = isDark ? colors.surface : ColorsManager.lightGray;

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
        if (showMethodPicker) ...[
          Row(
            children: [
              Expanded(
                child: _PaymentMethodChip(
                  labelKey: 'payment_method_bank',
                  selected: selectedMethod == PaymentMethod.bank,
                  icon: Icons.account_balance_rounded,
                  onTap: () => onMethodChanged?.call(PaymentMethod.bank),
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: _PaymentMethodChip(
                  labelKey: 'payment_method_zain',
                  selected: selectedMethod == PaymentMethod.zainCash,
                  leading: ClipOval(
                    child: Image.asset(
                      AssetsManager.zainLogo,
                      width: AppSizes.sp16,
                      height: AppSizes.sp16,
                      fit: BoxFit.cover,
                      matchTextDirection: false,
                    ),
                  ),
                  onTap: () => onMethodChanged?.call(PaymentMethod.zainCash),
                ),
              ),
              SizedBox(width: AppSizes.p8),
              Expanded(
                child: _PaymentMethodChip(
                  labelKey: 'payment_method_cliq',
                  selected: selectedMethod == PaymentMethod.cliq,
                  leading: ClipOval(
                    child: Image.asset(
                      AssetsManager.cliqLogo,
                      width: AppSizes.sp16,
                      height: AppSizes.sp16,
                      fit: BoxFit.cover,
                      matchTextDirection: false,
                    ),
                  ),
                  onTap: () => onMethodChanged?.call(PaymentMethod.cliq),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h12),
        ],
        if (selectedMethod == PaymentMethod.bank)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(AppSizes.p14),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppSizes.r16),
            ),
            child: Column(
              children: [
                CopyableInfoRow(
                  label: context.tr('order_summary_bank_name'),
                  value: context.displayText(payment.bankNameKey),
                  onCopy: () =>
                      _copy(context, context.displayText(payment.bankNameKey)),
                ),
                SizedBox(height: AppSizes.h14),
                CopyableInfoRow(
                  label: context.tr('order_summary_iban'),
                  value: payment.iban,
                  onCopy: () => _copy(context, payment.iban),
                ),
                SizedBox(height: AppSizes.h14),
                CopyableInfoRow(
                  label: context.tr('order_summary_beneficiary'),
                  value: context.displayText(payment.beneficiaryKey),
                  onCopy: () =>
                      _copy(context, context.displayText(payment.beneficiaryKey)),
                ),
                SizedBox(height: AppSizes.h14),
                InfoNoteBubble(
                  text: context.tr('order_summary_payment_note'),
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppSizes.r16),
            ),
            child: Text(
              context.tr(
                selectedMethod == PaymentMethod.zainCash
                    ? 'payment_method_zain_note'
                    : 'payment_method_cliq_note',
              ),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
                fontSize: AppSizes.sp13,
                height: 1.45,
              ),
            ),
          ),
      ],
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  const _PaymentMethodChip({
    required this.labelKey,
    required this.selected,
    required this.onTap,
    this.icon,
    this.leading,
  });

  final String labelKey;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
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
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  size: AppSizes.sp16,
                  color: selected ? ColorsManager.white : colors.subtitle,
                ),
                SizedBox(width: AppSizes.p4),
              ],
              Flexible(
                child: Text(
                  context.displayText(labelKey),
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
