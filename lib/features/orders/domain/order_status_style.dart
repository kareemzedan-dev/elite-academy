import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';

class OrderStatusStyle {
  const OrderStatusStyle({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}

extension OrderStatusX on OrderStatus {
  String get labelKey => switch (this) {
        OrderStatus.approved => 'orders_status_approved',
        OrderStatus.underReview => 'orders_status_under_review',
        OrderStatus.priceOffer => 'orders_status_price_offer',
        OrderStatus.waitingQuote => 'orders_status_waiting_quote',
        OrderStatus.delivered => 'orders_status_delivered',
        OrderStatus.inProgress => 'orders_status_in_progress',
        OrderStatus.editing => 'orders_status_editing',
        OrderStatus.rejected => 'orders_status_rejected',
      };

  OrderStatusStyle get style => switch (this) {
        OrderStatus.approved => const OrderStatusStyle(
            background: Color(0xFFEEE8FA),
            foreground: Color(0xFF7C5CBF),
          ),
        OrderStatus.underReview => const OrderStatusStyle(
            background: Color(0xFFE8EAED),
            foreground: Color(0xFF6B7280),
          ),
        OrderStatus.priceOffer => const OrderStatusStyle(
            background: Color(0xFFFFE8D6),
            foreground: Color(0xFFE67E22),
          ),
        OrderStatus.waitingQuote => const OrderStatusStyle(
            background: Color(0xFFD9F3F7),
            foreground: Color(0xFF0E8A9A),
          ),
        OrderStatus.delivered => const OrderStatusStyle(
            background: ColorsManager.successSoft,
            foreground: Color(0xFF15803D),
          ),
        OrderStatus.inProgress => const OrderStatusStyle(
            background: Color(0xFFE0F2FE),
            foreground: Color(0xFF026AA2),
          ),
        OrderStatus.editing => const OrderStatusStyle(
            background: Color(0xFFE0F2FE),
            foreground: Color(0xFF026AA2),
          ),
        OrderStatus.rejected => const OrderStatusStyle(
            background: Color(0xFFFEE2E2),
            foreground: Color(0xFFB91C1C),
          ),
      };
}

extension OrderKindX on OrderKind {
  String get labelKey => switch (this) {
        OrderKind.course => 'orders_kind_course',
        OrderKind.service => 'orders_kind_service',
      };

  Color get tagColor => switch (this) {
        OrderKind.course => ColorsManager.primary,
        OrderKind.service => ColorsManager.otpActiveBorder,
      };
}
