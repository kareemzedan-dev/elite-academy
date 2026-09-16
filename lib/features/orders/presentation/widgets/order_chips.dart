import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_filter_chip.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/order_status_style.dart';

class OrdersFilterChips extends StatelessWidget {
  const OrdersFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final OrdersFilter selected;
  final ValueChanged<OrdersFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    const filters = OrdersFilter.values;

    return SizedBox(
      height: AppSizes.h(40),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSizes.p16),
        itemCount: filters.length,
        separatorBuilder: (_, _) => SizedBox(width: AppSizes.p8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          return AppFilterChip(
            label: context.tr(filter.labelKey),
            isSelected: filter == selected,
            onTap: () => onSelected(filter),
          );
        },
      ),
    );
  }
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final style = status.style;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.p6,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
      ),
      child: Text(
        _localizedStatus(context),
        style: StylesManager.subtitleRegular(style.foreground).copyWith(
          fontSize: AppSizes.sp11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _localizedStatus(BuildContext context) {
    final key = status.labelKey;
    if (trExists(key)) return context.tr(key);
    return switch (status) {
      OrderStatus.rejected => context.isArabic ? 'مرفوض' : 'Rejected',
      OrderStatus.approved => context.isArabic ? 'معتمد' : 'Approved',
      OrderStatus.underReview =>
        context.isArabic ? 'قيد المراجعة' : 'Under review',
      OrderStatus.priceOffer =>
        context.isArabic ? 'يوجد عرض سعر' : 'Price offer available',
      OrderStatus.waitingQuote =>
        context.isArabic ? 'بانتظار عرض سعر' : 'Waiting for quote',
      OrderStatus.delivered => context.isArabic ? 'تم التسليم' : 'Delivered',
      OrderStatus.inProgress =>
        context.isArabic ? 'قيد التجهيز' : 'In progress',
      OrderStatus.editing =>
        context.isArabic ? 'جاري التعديل' : 'Editing in progress',
    };
  }
}

class OrderKindTag extends StatelessWidget {
  const OrderKindTag({super.key, required this.kind});

  final OrderKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.p6,
      ),
      decoration: BoxDecoration(
        color: kind.tagColor,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
      ),
      child: Text(
        context.tr(kind.labelKey),
        style: StylesManager.subtitleRegular(ColorsManager.white).copyWith(
          fontSize: AppSizes.sp11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class OrderDateChip extends StatelessWidget {
  const OrderDateChip({super.key, required this.date});

  final String date;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    // Cream/beige chip matching order-card reference (gold calendar accent).
    const cream = Color(0xFFF3EEE6);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.p6,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : cream,
        borderRadius: BorderRadius.circular(AppSizes.rFull),
        border: isDark ? Border.all(color: colors.tileBorder) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: AppSizes.sp12,
            color: ColorsManager.otpActiveBorder,
          ),
          SizedBox(width: AppSizes.p6),
          Text(
            date,
            style: StylesManager.subtitleRegular(colors.onSurface).copyWith(
              fontSize: AppSizes.sp11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
