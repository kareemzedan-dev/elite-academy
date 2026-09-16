import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/upload_order_payment_receipt_usecase.dart';

class UploadReceiptState extends Equatable {
  const UploadReceiptState({
    this.receipt,
    this.isSubmitting = false,
    this.errorKey,
    this.failure,
    this.createdOrderId,
  });

  final XFile? receipt;
  final bool isSubmitting;
  final String? errorKey;
  final Failure? failure;
  final String? createdOrderId;

  bool get hasReceipt => receipt != null;
  bool get canSubmit => hasReceipt && !isSubmitting;

  UploadReceiptState copyWith({
    XFile? receipt,
    bool? isSubmitting,
    String? errorKey,
    Failure? failure,
    String? createdOrderId,
    bool clearReceipt = false,
    bool clearError = false,
  }) {
    return UploadReceiptState(
      receipt: clearReceipt ? null : (receipt ?? this.receipt),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      failure: clearError ? null : (failure ?? this.failure),
      createdOrderId: createdOrderId ?? this.createdOrderId,
    );
  }

  @override
  List<Object?> get props =>
      [receipt?.path, isSubmitting, errorKey, failure, createdOrderId];
}

/// Final confirmation step: create order + upload receipt in one explicit submit.
class UploadReceiptCubit extends Cubit<UploadReceiptState> {
  UploadReceiptCubit({
    required CreateOrderUseCase createOrderUseCase,
    required UploadOrderPaymentReceiptUseCase uploadOrderPaymentReceiptUseCase,
    required this.draft,
    required this.paymentMethod,
    ImagePicker? picker,
  })  : _createOrderUseCase = createOrderUseCase,
        _uploadOrderPaymentReceiptUseCase = uploadOrderPaymentReceiptUseCase,
        _picker = picker ?? ImagePicker(),
        super(const UploadReceiptState()) {
    debugPrint(
      '[OrderFlow] Form opened → no API request '
      '(upload receipt; draft orderId=${draft.orderId})',
    );
  }

  final CreateOrderUseCase _createOrderUseCase;
  final UploadOrderPaymentReceiptUseCase _uploadOrderPaymentReceiptUseCase;
  final OrderSummaryData draft;
  final PaymentMethod paymentMethod;
  final ImagePicker _picker;

  void attachReceipt(XFile file) {
    emit(state.copyWith(receipt: file, clearError: true));
  }

  Future<void> pickReceipt() async {
    emit(state.copyWith(clearError: true));
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 2048,
      );
      if (file == null) return;
      debugPrint('[OrderFlow] Form changed → local state only (receipt picked)');
      emit(state.copyWith(receipt: file));
    } catch (_) {
      emit(state.copyWith(errorKey: 'upload_receipt_pick_error'));
    }
  }

  void clearReceipt() {
    emit(state.copyWith(clearReceipt: true));
  }

  Future<bool> submit() async {
    debugPrint('[OrderFlow] Final submit clicked');

    if (state.isSubmitting) {
      debugPrint('[OrderFlow] Duplicate submit ignored');
      return false;
    }
    if (!state.hasReceipt) {
      emit(state.copyWith(errorKey: 'upload_receipt_pick_error'));
      debugPrint('[OrderFlow] Validation failed → receipt required');
      return false;
    }

    final needsCreate = (state.createdOrderId == null ||
            state.createdOrderId!.isEmpty) &&
        (draft.orderId == null || draft.orderId!.isEmpty);
    if (needsCreate) {
      if (draft.isService) {
        if (draft.serviceId == null || draft.serviceId!.isEmpty) {
          emit(state.copyWith(
            failure: const UnknownFailure(message: 'error_unknown'),
          ));
          return false;
        }
      } else if (draft.courseId == null || draft.courseId!.isEmpty) {
        emit(state.copyWith(
          failure: const UnknownFailure(message: 'error_unknown'),
        ));
        return false;
      }
    }

    debugPrint('[OrderFlow] Validation passed');
    emit(state.copyWith(isSubmitting: true, clearError: true));

    var orderId = (state.createdOrderId ?? draft.orderId)?.trim() ?? '';

    if (orderId.isEmpty) {
      debugPrint('[OrderFlow] Creating order → POST');
      final createResult = await _createOrderUseCase(
        type: draft.orderType,
        courseId: draft.isService ? null : draft.courseId,
        serviceId: draft.isService ? draft.serviceId : null,
        requestFields: draft.requestFields,
        couponCode: draft.couponCode,
        attachment: draft.attachment,
      );

      final created = createResult.fold(
        onFailure: (failure) {
          emit(state.copyWith(isSubmitting: false, failure: failure));
          return null;
        },
        onSuccess: (order) => order,
      );
      if (created == null) return false;
      orderId = created.id;
      emit(state.copyWith(createdOrderId: orderId, isSubmitting: true));
      debugPrint(
        '[OrderFlow] Order created successfully id=$orderId',
      );
    }

    final file = state.receipt!;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.name),
      'paymentMethod': _mapPaymentMethod(paymentMethod),
    });

    final uploadResult = await _uploadOrderPaymentReceiptUseCase(
      id: orderId,
      formData: formData,
    );

    return uploadResult.fold(
      onFailure: (failure) {
        emit(state.copyWith(isSubmitting: false, failure: failure));
        return false;
      },
      onSuccess: (_) {
        debugPrint('[OrderFlow] Receipt uploaded successfully');
        emit(state.copyWith(isSubmitting: false));
        return true;
      },
    );
  }

  String _mapPaymentMethod(PaymentMethod method) {
    return switch (method) {
      PaymentMethod.bank => 'bank_transfer',
      PaymentMethod.zainCash => 'zaincash',
      PaymentMethod.cliq => 'cliq',
    };
  }
}
