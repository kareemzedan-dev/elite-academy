import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/support/domain/entities/payment_settings_entity.dart';
import 'package:elite_academy/features/support/domain/usecases/get_payment_settings_usecase.dart';

class OrderSummaryState extends Equatable {
  const OrderSummaryState({
    required this.data,
    this.method = PaymentMethod.bank,
    this.isLoadingPayment = false,
    this.paymentFailure,
    this.couponCode = '',
    this.couponAppliedLocally = false,
    this.couponError,
  });

  final OrderSummaryData data;
  final PaymentMethod method;
  final bool isLoadingPayment;
  final Failure? paymentFailure;
  final String couponCode;
  /// Coupon text saved locally for the final create — no backend order yet.
  final bool couponAppliedLocally;
  final String? couponError;

  OrderSummaryState copyWith({
    OrderSummaryData? data,
    PaymentMethod? method,
    bool? isLoadingPayment,
    Failure? paymentFailure,
    bool clearFailure = false,
    String? couponCode,
    bool? couponAppliedLocally,
    String? couponError,
    bool clearCouponError = false,
  }) {
    return OrderSummaryState(
      data: data ?? this.data,
      method: method ?? this.method,
      isLoadingPayment: isLoadingPayment ?? this.isLoadingPayment,
      paymentFailure:
          clearFailure ? null : (paymentFailure ?? this.paymentFailure),
      couponCode: couponCode ?? this.couponCode,
      couponAppliedLocally:
          couponAppliedLocally ?? this.couponAppliedLocally,
      couponError:
          clearCouponError ? null : (couponError ?? this.couponError),
    );
  }

  @override
  List<Object?> get props => [
        data,
        method,
        isLoadingPayment,
        paymentFailure,
        couponCode,
        couponAppliedLocally,
        couponError,
      ];
}

/// Order summary keeps checkout data local. It must NEVER create a backend order.
class OrderSummaryCubit extends Cubit<OrderSummaryState> {
  OrderSummaryCubit({
    required GetPaymentSettingsUseCase getPaymentSettingsUseCase,
    required OrderSummaryData data,
  })  : _getPaymentSettingsUseCase = getPaymentSettingsUseCase,
        super(OrderSummaryState(data: data)) {
    debugPrint(
      '[OrderFlow] Form opened → no API request '
      '(courseId=${data.courseId} serviceId=${data.serviceId} '
      'orderId=${data.orderId})',
    );
  }

  final GetPaymentSettingsUseCase _getPaymentSettingsUseCase;

  Future<void> loadPaymentSettings() async {
    emit(state.copyWith(isLoadingPayment: true, clearFailure: true));
    final result = await _getPaymentSettingsUseCase();
    result.fold(
      onFailure: (failure) => emit(state.copyWith(
        isLoadingPayment: false,
        paymentFailure: failure,
      )),
      onSuccess: (settings) {
        emit(state.copyWith(
          isLoadingPayment: false,
          data: state.data.copyWithPayment(_mapPayment(settings)),
        ));
      },
    );
  }

  void selectMethod(PaymentMethod method) {
    if (state.method == method) return;
    debugPrint('[OrderFlow] Form changed → local state only (method=$method)');
    emit(state.copyWith(method: method));
  }

  void onCouponCodeChanged(String value) {
    if (state.couponCode == value) return;
    debugPrint('[OrderFlow] Form changed → local state only (coupon typing)');
    emit(state.copyWith(
      couponCode: value,
      couponAppliedLocally: false,
      clearCouponError: true,
      data: state.data.copyWith(clearCouponCode: true),
    ));
  }

  /// Stores the coupon locally for the final create — does NOT POST an order.
  void applyCoupon() {
    final code = state.couponCode.trim();
    if (code.isEmpty) {
      emit(state.copyWith(couponError: 'order_summary_coupon_hint'));
      return;
    }
    debugPrint(
      '[OrderFlow] Form changed → local state only (coupon applied locally=$code)',
    );
    emit(state.copyWith(
      couponAppliedLocally: true,
      clearCouponError: true,
      data: state.data.copyWith(couponCode: code),
    ));
  }

  /// Snapshot for the receipt step — still no backend order.
  OrderSummaryData checkoutDraft() {
    final code = state.couponAppliedLocally
        ? state.couponCode.trim()
        : (state.data.couponCode?.trim() ?? '');
    return state.data.copyWith(
      clearOrderId: true,
      couponCode: code.isEmpty ? null : code,
      clearCouponCode: code.isEmpty,
    );
  }

  PaymentInfo _mapPayment(PaymentSettingsEntity settings) {
    return PaymentInfo(
      bankNameKey: settings.bankName?.isNotEmpty == true
          ? settings.bankName!
          : 'order_summary_bank_value',
      iban: settings.bankIban?.isNotEmpty == true
          ? settings.bankIban!
          : 'JO00 ARAB 0000 0000',
      beneficiaryKey: settings.bankBeneficiaryName?.isNotEmpty == true
          ? settings.bankBeneficiaryName!
          : 'order_summary_beneficiary_value',
    );
  }
}
