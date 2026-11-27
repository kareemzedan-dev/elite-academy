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
    this.paymentWays = const [],
    this.selectedWayId,
    this.isLoadingPayment = false,
    this.paymentFailure,
    this.couponCode = '',
    this.couponAppliedLocally = false,
    this.couponError,
  });

  final OrderSummaryData data;
  final PaymentMethod method;
  final List<PaymentWay> paymentWays;
  final String? selectedWayId;
  final bool isLoadingPayment;
  final Failure? paymentFailure;
  final String couponCode;
  /// Coupon text saved locally for the final create — no backend order yet.
  final bool couponAppliedLocally;
  final String? couponError;

  PaymentWay? get selectedWay {
    if (paymentWays.isEmpty) return null;
    final id = selectedWayId;
    if (id == null) return paymentWays.first;
    for (final way in paymentWays) {
      if (way.id == id) return way;
    }
    return paymentWays.first;
  }

  OrderSummaryState copyWith({
    OrderSummaryData? data,
    PaymentMethod? method,
    List<PaymentWay>? paymentWays,
    String? selectedWayId,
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
      paymentWays: paymentWays ?? this.paymentWays,
      selectedWayId: selectedWayId ?? this.selectedWayId,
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
        paymentWays,
        selectedWayId,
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
        final ways = _mapWays(settings);
        final selected = ways.isEmpty ? null : ways.first;
        debugPrint(
          '[OrderFlow] Payment settings loaded ways=${ways.length}',
        );
        emit(state.copyWith(
          isLoadingPayment: false,
          paymentWays: ways,
          selectedWayId: selected?.id,
          method: selected?.type ?? PaymentMethod.bank,
          data: state.data.copyWithPayment(_mapPayment(settings)),
        ));
      },
    );
  }

  void selectMethod(PaymentMethod method) {
    PaymentWay? match;
    for (final way in state.paymentWays) {
      if (way.type == method) {
        match = way;
        break;
      }
    }
    selectWay(match?.id ?? method.name);
  }

  void selectWay(String id) {
    PaymentWay? match;
    for (final way in state.paymentWays) {
      if (way.id == id) {
        match = way;
        break;
      }
    }
    if (match == null || state.selectedWayId == id) return;
    debugPrint('[OrderFlow] Form changed → local state only (way=$id)');
    emit(state.copyWith(selectedWayId: id, method: match.type));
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

  /// Snapshot for the receipt step. Keeps [OrderSummaryData.orderId] when
  /// paying an existing quote / pending order.
  OrderSummaryData checkoutDraft() {
    final code = state.couponAppliedLocally
        ? state.couponCode.trim()
        : (state.data.couponCode?.trim() ?? '');
    return state.data.copyWith(
      couponCode: code.isEmpty ? null : code,
      clearCouponCode: code.isEmpty,
    );
  }

  PaymentInfo _mapPayment(PaymentSettingsEntity settings) {
    final banks = _resolvedBanks(settings);
    final first = banks.isEmpty ? null : banks.first;
    return PaymentInfo(
      bankNameKey: (first?.bankName.isNotEmpty == true)
          ? first!.bankName
          : 'order_summary_bank_value',
      iban: first?.iban.trim() ?? '',
      beneficiaryKey: (first?.beneficiaryName.isNotEmpty == true)
          ? first!.beneficiaryName
          : 'order_summary_beneficiary_value',
    );
  }

  List<PaymentWay> _mapWays(PaymentSettingsEntity settings) {
    final ways = <PaymentWay>[];

    for (final bank in _resolvedBanks(settings)) {
      ways.add(
        PaymentWay(
          id: 'bank-${bank.id.isEmpty ? bank.iban : bank.id}',
          type: PaymentMethod.bank,
          titleKey: bank.bankName.isNotEmpty
              ? bank.bankName
              : 'payment_method_bank',
          isRawTitle: bank.bankName.isNotEmpty,
          rows: [
            if (bank.bankName.isNotEmpty)
              PaymentDetailRow(
                labelKey: 'order_summary_bank_name',
                value: bank.bankName,
              ),
            if (bank.iban.isNotEmpty)
              PaymentDetailRow(
                labelKey: 'order_summary_iban',
                value: bank.iban,
              ),
            if (bank.beneficiaryName.isNotEmpty)
              PaymentDetailRow(
                labelKey: 'order_summary_beneficiary',
                value: bank.beneficiaryName,
              ),
          ],
        ),
      );
    }

    for (final method in _resolvedMethods(settings)) {
      final type = _typeFromName(method.name);
      final rows = <PaymentDetailRow>[];
      if (method.value.trim().isNotEmpty) {
        rows.add(
          PaymentDetailRow(
            labelKey: _valueLabelFor(type),
            value: method.value.trim(),
          ),
        );
      }
      for (final field in method.fields) {
        if (field.value.trim().isEmpty) continue;
        final already = rows.any(
          (r) => r.value.trim() == field.value.trim(),
        );
        if (already) continue;
        rows.add(
          PaymentDetailRow(
            labelKey: _fieldLabelKey(field.key),
            value: field.value.trim(),
            isRawLabel: _fieldLabelKey(field.key) == field.key,
          ),
        );
      }

      ways.add(
        PaymentWay(
          id: 'method-${type.name}-${method.name}-${method.value}',
          type: type,
          titleKey: _titleKeyFor(type, method.name),
          isRawTitle: type == PaymentMethod.bank && method.name.isNotEmpty,
          rows: rows,
        ),
      );
    }

    return ways;
  }

  List<PaymentBankAccount> _resolvedBanks(PaymentSettingsEntity settings) {
    if (settings.banks.isNotEmpty) return settings.banks;
    if ((settings.bankIban ?? '').trim().isEmpty &&
        (settings.bankName ?? '').trim().isEmpty) {
      return const [];
    }
    return [
      PaymentBankAccount(
        id: 'legacy-bank',
        bankName: settings.bankName ?? '',
        iban: settings.bankIban ?? '',
        beneficiaryName: settings.bankBeneficiaryName ?? '',
      ),
    ];
  }

  List<PaymentMethodOption> _resolvedMethods(PaymentSettingsEntity settings) {
    if (settings.methods.isNotEmpty) return settings.methods;
    final fallback = <PaymentMethodOption>[];
    if ((settings.cliqHandle ?? '').trim().isNotEmpty) {
      fallback.add(
        PaymentMethodOption(name: 'CliQ', value: settings.cliqHandle!.trim()),
      );
    }
    if ((settings.zainCashHandle ?? '').trim().isNotEmpty) {
      fallback.add(
        PaymentMethodOption(
          name: 'ZainCash',
          value: settings.zainCashHandle!.trim(),
        ),
      );
    }
    return fallback;
  }

  PaymentMethod _typeFromName(String name) {
    final n = name.toLowerCase().replaceAll(' ', '');
    if (n.contains('zain')) return PaymentMethod.zainCash;
    if (n.contains('cliq') || n.contains('كليك') || n.contains('كلك')) {
      return PaymentMethod.cliq;
    }
    if (n.contains('bank') || n.contains('بنك')) return PaymentMethod.bank;
    return PaymentMethod.cliq;
  }

  String _titleKeyFor(PaymentMethod type, String rawName) {
    return switch (type) {
      PaymentMethod.bank =>
        rawName.isNotEmpty ? rawName : 'payment_method_bank',
      PaymentMethod.zainCash => 'payment_method_zain',
      PaymentMethod.cliq => 'payment_method_cliq',
    };
  }

  String _valueLabelFor(PaymentMethod type) {
    return switch (type) {
      PaymentMethod.bank => 'order_summary_iban',
      PaymentMethod.zainCash => 'payment_zain_number',
      PaymentMethod.cliq => 'payment_cliq_handle',
    };
  }

  String _fieldLabelKey(String key) {
    switch (key.toLowerCase().trim()) {
      case 'handle':
      case 'alias':
        return 'payment_cliq_handle';
      case 'phone':
      case 'mobile':
      case 'number':
        return 'payment_phone';
      case 'iban':
        return 'order_summary_iban';
      case 'bankname':
      case 'bank':
        return 'order_summary_bank_name';
      default:
        return key;
    }
  }
}
