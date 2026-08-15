import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/presentation/view_models/orders_view_model.dart';
import 'package:elite_academy/features/orders/presentation/views/order_details_view.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_card.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_chips.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_reject_offer_sheet.dart';
import 'package:elite_academy/features/orders/presentation/widgets/orders_empty_state.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OrdersViewModel(),
      child: const _OrdersBody(),
    );
  }
}

class _OrdersBody extends StatelessWidget {
  const _OrdersBody();

  void _openDetails(BuildContext context, OrderItem order) {
    if (order.isCourse) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const CourseHomeView(),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailsView(order: order),
      ),
    );
  }

  void _acceptOffer(BuildContext context, OrderItem order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderSummaryView(
          data: OrderSummaryData(
            titleKey: order.titleKey,
            imageAsset: order.imageAsset,
            price: order.totalPrice ?? '25.00',
            rating: 0,
            maxRating: 5,
            lecturesCount: 0,
            hoursCount: 0,
            payment: OrderSummaryData.demoPayment,
            isService: true,
            priceLabelKey: 'order_summary_service_price',
          ),
        ),
      ),
    );
  }

  Future<void> _rejectOffer(BuildContext context) async {
    final confirmed = await OrderRejectOfferSheet.show(context);
    if (confirmed == true && context.mounted) {
      // Demo: dismiss only; no backend mutation yet.
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final vm = context.watch<OrdersViewModel>();
    final orders = vm.visibleOrders;

    return ColoredBox(
      color: ColorsManager.primary,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: HomeHeader(
              supportBadge: vm.supportBadge,
              notificationBadge: vm.notificationBadge,
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? colors.sheet
                    : ColorsManager.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SizedBox(height: AppSizes.h16),
                  OrdersFilterChips(
                    selected: vm.filter,
                    onSelected: vm.selectFilter,
                  ),
                  SizedBox(height: AppSizes.h12),
                  Expanded(
                    child: orders.isEmpty
                        ? const OrdersEmptyState()
                        : ListView.separated(
                            padding: EdgeInsetsDirectional.only(
                              start: AppSizes.p16,
                              end: AppSizes.p16,
                              bottom: AppSizes.h24,
                            ),
                            itemCount: orders.length,
                            separatorBuilder: (_, _) =>
                                SizedBox(height: AppSizes.h12),
                            itemBuilder: (context, index) {
                              final order = orders[index];
                              return OrderCard(
                                order: order,
                                onDetails: () => _openDetails(context, order),
                                onAccept: order.hasPriceOffer
                                    ? () => _acceptOffer(context, order)
                                    : null,
                                onReject: order.hasPriceOffer
                                    ? () => _rejectOffer(context)
                                    : null,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
