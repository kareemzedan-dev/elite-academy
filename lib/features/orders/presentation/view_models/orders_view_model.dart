import 'package:flutter/foundation.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersFilter _filter = OrdersFilter.all;
  bool _forceEmpty = false;

  int get supportBadge => 1;
  int get notificationBadge => 3;
  OrdersFilter get filter => _filter;

  List<OrderItem> get visibleOrders {
    if (_forceEmpty) return const [];
    final all = OrdersDemoData.items;
    return switch (_filter) {
      OrdersFilter.all => all,
      OrdersFilter.courses =>
        all.where((o) => o.kind == OrderKind.course).toList(),
      OrdersFilter.services =>
        all.where((o) => o.kind == OrderKind.service).toList(),
    };
  }

  void selectFilter(OrdersFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  /// Demo helper for empty-state screenshot.
  void setEmptyDemo(bool value) {
    _forceEmpty = value;
    notifyListeners();
  }
}
