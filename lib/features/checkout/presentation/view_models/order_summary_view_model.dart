import 'package:flutter/material.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';

class OrderSummaryViewModel extends ChangeNotifier {
  OrderSummaryViewModel({OrderSummaryData? data})
      : data = data ?? OrderSummaryData.demo;

  final OrderSummaryData data;

  PaymentMethod _method = PaymentMethod.bank;

  PaymentMethod get method => _method;

  void selectMethod(PaymentMethod method) {
    if (_method == method) return;
    _method = method;
    notifyListeners();
  }
}
