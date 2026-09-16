import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/usecases/get_orders_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/reject_order_quote_usecase.dart';

enum OrdersStatus { initial, loading, loaded, error }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.filter = OrdersFilter.all,
    this.orders = const [],
    this.supportBadge = 0,
    this.notificationBadge = 0,
    this.failure,
  });

  final OrdersStatus status;
  final OrdersFilter filter;
  final List<OrderItem> orders;
  final int supportBadge;
  final int notificationBadge;
  final Failure? failure;

  List<OrderItem> get visibleOrders {
    return switch (filter) {
      OrdersFilter.all => orders,
      OrdersFilter.courses =>
        orders.where((o) => o.kind == OrderKind.course).toList(),
      OrdersFilter.services =>
        orders.where((o) => o.kind == OrderKind.service).toList(),
    };
  }

  bool get isLoading => status == OrdersStatus.loading;
  bool get hasError => status == OrdersStatus.error;
  bool get isEmpty =>
      status == OrdersStatus.loaded && visibleOrders.isEmpty;

  OrdersState copyWith({
    OrdersStatus? status,
    OrdersFilter? filter,
    List<OrderItem>? orders,
    int? supportBadge,
    int? notificationBadge,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return OrdersState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      orders: orders ?? this.orders,
      supportBadge: supportBadge ?? this.supportBadge,
      notificationBadge: notificationBadge ?? this.notificationBadge,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props =>
      [status, filter, orders, supportBadge, notificationBadge, failure];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({
    required GetOrdersUseCase getOrdersUseCase,
    required RejectOrderQuoteUseCase rejectOrderQuoteUseCase,
  })  : _getOrdersUseCase = getOrdersUseCase,
        _rejectOrderQuoteUseCase = rejectOrderQuoteUseCase,
        super(const OrdersState());

  final GetOrdersUseCase _getOrdersUseCase;
  final RejectOrderQuoteUseCase _rejectOrderQuoteUseCase;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: OrdersStatus.loading, clearFailure: true));
    await _fetchOrders(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Orders',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchOrders(silent: true),
    );
  }

  Future<bool> _fetchOrders({required bool silent}) async {
    final result = await _getOrdersUseCase();
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Orders] failed: $failure');
          return false;
        }
        emit(state.copyWith(
          status: OrdersStatus.error,
          failure: failure,
        ));
        return false;
      },
      onSuccess: (orders) {
        emit(state.copyWith(
          status: OrdersStatus.loaded,
          orders: orders,
          clearFailure: true,
        ));
        return true;
      },
    );
  }

  void selectFilter(OrdersFilter filter) {
    if (state.filter == filter) return;
    emit(state.copyWith(filter: filter));
  }

  Future<bool> rejectQuote(String orderId) async {
    final result = await _rejectOrderQuoteUseCase(orderId);
    return result.fold(
      onFailure: (_) => false,
      onSuccess: (updated) {
        final next = state.orders.map((order) {
          final isTarget = order.id == orderId ||
              (updated.id.isNotEmpty && order.id == updated.id);
          if (!isTarget) return order;
          if (updated.id.isNotEmpty) {
            return updated.copyWith(status: OrderStatus.rejected);
          }
          return order.copyWith(status: OrderStatus.rejected);
        }).toList();
        emit(state.copyWith(orders: next));
        return true;
      },
    );
  }
}
