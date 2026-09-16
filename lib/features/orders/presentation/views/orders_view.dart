import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/usecases/get_orders_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/reject_order_quote_usecase.dart';
import 'package:elite_academy/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:elite_academy/features/orders/presentation/views/order_details_view.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_card.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_chips.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_reject_offer_sheet.dart';
import 'package:elite_academy/features/orders/presentation/widgets/orders_empty_state.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(
        getOrdersUseCase: context.read<GetOrdersUseCase>(),
        rejectOrderQuoteUseCase: context.read<RejectOrderQuoteUseCase>(),
      )..load(),
      child: const _OrdersBody(),
    );
  }
}

class _OrdersBody extends StatelessWidget {
  const _OrdersBody();

  void _openDetails(BuildContext context, OrderItem order) {
    final canOpenCourseHome =
        order.isCourse && order.status == OrderStatus.approved;
    if (canOpenCourseHome) {
      final courseId = order.courseId?.trim();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseHomeView(
            courseId: (courseId == null || courseId.isEmpty) ? null : courseId,
            orderId: order.id,
          ),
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
            price: order.totalPrice ?? '0.00',
            rating: 0,
            maxRating: 5,
            lecturesCount: 0,
            hoursCount: 0,
            payment: OrderSummaryData.pendingPayment,
            isService: true,
            priceLabelKey: 'order_summary_service_price',
            orderId: order.id,
          ),
        ),
      ),
    );
  }

  Future<void> _rejectOffer(BuildContext context, OrderItem order) async {
    final confirmed = await OrderRejectOfferSheet.show(context);
    if (confirmed == true && context.mounted) {
      await context.read<OrdersCubit>().rejectQuote(order.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final cubit = context.read<OrdersCubit>();

    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final orders = state.visibleOrders;

        return ColoredBox(
          color: ColorsManager.primary,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: HomeHeader(
                  supportBadge: state.supportBadge,
                  notificationBadge: state.notificationBadge,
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
                        selected: state.filter,
                        onSelected: cubit.selectFilter,
                      ),
                      SizedBox(height: AppSizes.h12),
                      Expanded(
                        child: state.isLoading
                            ? const OrdersListShimmer()
                            : state.hasError
                                ? AppPullRefresh.fill(
                                    onRefresh: cubit.refresh,
                                    child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(AppSizes.p24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            failureMessage(state.failure!),
                                            textAlign: TextAlign.center,
                                          ),
                                          SizedBox(height: AppSizes.h12),
                                          TextButton(
                                            onPressed: cubit.load,
                                            child: const Text('Retry'),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ),
                                  )
                                : orders.isEmpty
                                    ? AppPullRefresh.fill(
                                        onRefresh: cubit.refresh,
                                        child: const OrdersEmptyState(),
                                      )
                                    : AppPullRefresh(
                                        onRefresh: cubit.refresh,
                                        child: ListView.separated(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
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
                                            onDetails: () =>
                                                _openDetails(context, order),
                                            onAccept: order.hasPriceOffer
                                                ? () =>
                                                    _acceptOffer(context, order)
                                                : null,
                                            onReject: order.hasPriceOffer
                                                ? () => _rejectOffer(
                                                      context,
                                                      order,
                                                    )
                                                : null,
                                          );
                                        },
                                      ),
                                      ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
