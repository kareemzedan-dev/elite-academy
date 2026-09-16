import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

class ServiceRequestState extends Equatable {
  const ServiceRequestState({
    required this.service,
    this.description = '',
    this.subject = '',
    this.level = '',
    this.sessions = 1,
    this.uploadedFile,
    this.isPickingFile = false,
    this.isSubmitting = false,
    this.createdOrder,
    this.failure,
    this.pickErrorKey,
  });

  final ServiceItem service;
  final String description;
  final String subject;
  final String level;
  final int sessions;
  final XFile? uploadedFile;
  final bool isPickingFile;
  final bool isSubmitting;
  final OrderItem? createdOrder;
  final Failure? failure;
  final String? pickErrorKey;

  static const List<int> sessionOptions = [1, 2, 3, 4, 5, 6, 8, 10];

  bool get isFormValid {
    switch (service.formType) {
      case ServiceFormType.customQuote:
      case ServiceFormType.thesis:
        return description.trim().isNotEmpty;
      case ServiceFormType.lessons:
        return subject.trim().isNotEmpty && level.trim().isNotEmpty;
    }
  }

  bool get canSubmit => isFormValid && !isSubmitting && !isPickingFile;

  ServiceRequestState copyWith({
    String? description,
    String? subject,
    String? level,
    int? sessions,
    XFile? uploadedFile,
    bool? isPickingFile,
    bool? isSubmitting,
    OrderItem? createdOrder,
    Failure? failure,
    String? pickErrorKey,
    bool clearFile = false,
    bool clearFailure = false,
    bool clearPickError = false,
  }) {
    return ServiceRequestState(
      service: service,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      level: level ?? this.level,
      sessions: sessions ?? this.sessions,
      uploadedFile: clearFile ? null : (uploadedFile ?? this.uploadedFile),
      isPickingFile: isPickingFile ?? this.isPickingFile,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdOrder: createdOrder ?? this.createdOrder,
      failure: clearFailure ? null : (failure ?? this.failure),
      pickErrorKey: clearPickError ? null : (pickErrorKey ?? this.pickErrorKey),
    );
  }

  @override
  List<Object?> get props => [
        service,
        description,
        subject,
        level,
        sessions,
        uploadedFile?.path,
        isPickingFile,
        isSubmitting,
        createdOrder,
        failure,
        pickErrorKey,
      ];
}

class ServiceRequestCubit extends Cubit<ServiceRequestState> {
  ServiceRequestCubit({
    required ServiceItem service,
    required CreateOrderUseCase createOrderUseCase,
    ImagePicker? picker,
  })  : _createOrderUseCase = createOrderUseCase,
        _picker = picker ?? ImagePicker(),
        super(ServiceRequestState(service: service)) {
    debugPrint(
      '[OrderFlow] Form opened → no API request (serviceId=${service.id})',
    );
  }

  final CreateOrderUseCase _createOrderUseCase;
  final ImagePicker _picker;

  static const List<int> sessionOptions = ServiceRequestState.sessionOptions;

  void setDescription(String value) {
    debugPrint('[OrderFlow] Form changed → local state only (description)');
    emit(state.copyWith(description: value, clearFailure: true));
  }

  void setSubject(String value) {
    debugPrint('[OrderFlow] Form changed → local state only (subject)');
    emit(state.copyWith(subject: value, clearFailure: true));
  }

  void setLevel(String value) {
    debugPrint('[OrderFlow] Form changed → local state only (level)');
    emit(state.copyWith(level: value, clearFailure: true));
  }

  void setSessions(int value) {
    debugPrint('[OrderFlow] Form changed → local state only (sessions=$value)');
    emit(state.copyWith(sessions: value));
  }

  Future<void> pickFile() async {
    emit(state.copyWith(isPickingFile: true, clearPickError: true));
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 2048,
      );
      if (isClosed) return;
      if (file == null) {
        emit(state.copyWith(isPickingFile: false));
        return;
      }
      debugPrint('[OrderFlow] Form changed → local state only (file picked)');
      emit(
        state.copyWith(
          uploadedFile: file,
          isPickingFile: false,
          clearPickError: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isPickingFile: false,
          pickErrorKey: 'upload_receipt_pick_error',
        ),
      );
    }
  }

  void clearFile() => emit(state.copyWith(clearFile: true, clearPickError: true));

  /// Builds request payload from local form state — no network.
  Map<String, dynamic>? buildRequestFields() {
    if (!state.isFormValid) return null;
    final fields = _mapRequestFields();
    if (state.service.formType != ServiceFormType.lessons) {
      final text = state.description.trim();
      fields.putIfAbsent('topic', () => text);
      fields.putIfAbsent('description', () => text);
    }
    return fields;
  }

  Map<String, dynamic> _mapRequestFields() {
    final schema = state.service.requestFormFields;
    if (schema.isNotEmpty) {
      return _fieldsFromSchema(schema);
    }
    return _fallbackFields();
  }

  Map<String, dynamic> _fieldsFromSchema(List<ServiceFormField> schema) {
    final fields = <String, dynamic>{};
    for (final field in schema) {
      final value = _valueForField(field);
      if (value == null) continue;
      if (value is String && value.isEmpty) continue;
      fields[field.key] = value;
    }
    return fields;
  }

  Object? _valueForField(ServiceFormField field) {
    if (field.isFile) {
      return null;
    }
    switch (field.key) {
      case 'subject':
        return state.subject.trim();
      case 'level':
        return state.level.trim();
      case 'sessions':
        return state.sessions;
      default:
        return state.description.trim();
    }
  }

  Map<String, dynamic> _fallbackFields() {
    switch (state.service.formType) {
      case ServiceFormType.customQuote:
      case ServiceFormType.thesis:
        final text = state.description.trim();
        return {
          'description': text,
          'topic': text,
        };
      case ServiceFormType.lessons:
        return {
          'subject': state.subject.trim(),
          'level': state.level.trim(),
          'sessions': state.sessions,
        };
    }
  }

  OrderCreateFile? attachmentFromPickedFile() {
    final file = state.uploadedFile;
    if (file == null) return null;
    return OrderCreateFile(path: file.path, filename: file.name);
  }

  /// Quote requests are created on this explicit final submit (no receipt step).
  Future<OrderItem?> submitQuoteRequest() async {
    debugPrint('[OrderFlow] Final submit clicked (quote service)');
    if (state.isSubmitting) {
      debugPrint('[OrderFlow] Duplicate submit ignored');
      return null;
    }
    if (state.createdOrder != null) {
      debugPrint('[OrderFlow] Reusing existing order id=${state.createdOrder!.id}');
      return state.createdOrder;
    }
    if (!state.isFormValid || !state.service.isQuote) return null;

    debugPrint('[OrderFlow] Validation passed');
    final fields = buildRequestFields();
    if (fields == null) {
      debugPrint('[OrderFlow] Validation failed → empty request fields');
      return null;
    }

    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    debugPrint('[OrderFlow] Creating order → POST');
    try {
      final result = await _createOrderUseCase(
        type: 'service',
        serviceId: state.service.id,
        requestFields: fields,
        attachment: attachmentFromPickedFile(),
      );

      if (isClosed) return null;
      return result.fold(
        onFailure: (failure) {
          emit(state.copyWith(isSubmitting: false, failure: failure));
          return null;
        },
        onSuccess: (order) {
          debugPrint(
            '[OrderFlow] Order created successfully id=${order.id}',
          );
          emit(state.copyWith(isSubmitting: false, createdOrder: order));
          return order;
        },
      );
    } catch (error, stack) {
      debugPrint('[OrderFlow] Creating order failed: $error');
      debugPrint('$stack');
      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            failure: UnknownFailure(message: error.toString()),
          ),
        );
      }
      return null;
    }
  }
}
