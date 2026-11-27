import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/features/orders/domain/entities/order_create_file.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/usecases/get_service_by_id_usecase.dart';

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
    this.isLoadingSchema = false,
    this.fieldValues = const {},
    this.fieldFiles = const {},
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
  final bool isLoadingSchema;
  final Map<String, String> fieldValues;
  final Map<String, XFile> fieldFiles;

  static const List<int> sessionOptions = [1, 2, 3, 4, 5, 6, 8, 10];

  String fieldValue(String key) => fieldValues[key]?.trim() ?? '';

  String fieldValueFor(ServiceFormField field) {
    final byInstance = fieldValues[field.instanceId];
    if (byInstance != null && byInstance.trim().isNotEmpty) {
      return byInstance.trim();
    }
    if (field.instanceId != field.key) {
      final byKey = fieldValues[field.key];
      if (byKey != null && byKey.trim().isNotEmpty) return byKey.trim();
    }
    return '';
  }

  bool get isFormValid {
    final groups = service.requestFormFieldsByKey;
    if (groups.isNotEmpty) {
      for (final instances in groups.values) {
        final needsValue = instances.any((field) => field.required);
        if (!needsValue) continue;
        final hasValue = instances.any((field) => _schemaValue(field) != null);
        if (!hasValue) return false;
      }
      return true;
    }
    switch (service.formType) {
      case ServiceFormType.customQuote:
      case ServiceFormType.thesis:
        return description.trim().isNotEmpty;
      case ServiceFormType.lessons:
        return subject.trim().isNotEmpty && level.trim().isNotEmpty;
    }
  }

  Object? _schemaValue(ServiceFormField field) {
    if (field.isFile) {
      final file = fieldFiles[field.instanceId];
      final name = file?.name.trim();
      if (name != null && name.isNotEmpty) return name;
    }
    final typed = fieldValueFor(field);
    if (field.isNumber) {
      return int.tryParse(typed);
    }
    if (typed.isEmpty) return null;
    return typed;
  }

  bool get canSubmit =>
      isFormValid && !isSubmitting && !isPickingFile && !isLoadingSchema;

  ServiceRequestState copyWith({
    ServiceItem? service,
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
    bool? isLoadingSchema,
    Map<String, String>? fieldValues,
    Map<String, XFile>? fieldFiles,
    bool clearFile = false,
    String? clearFieldFileId,
    bool clearFailure = false,
    bool clearPickError = false,
  }) {
    var nextFiles = fieldFiles ?? this.fieldFiles;
    if (clearFile) {
      nextFiles = const {};
    } else if (clearFieldFileId != null) {
      nextFiles = Map<String, XFile>.from(nextFiles)..remove(clearFieldFileId);
    }
    return ServiceRequestState(
      service: service ?? this.service,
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
      isLoadingSchema: isLoadingSchema ?? this.isLoadingSchema,
      fieldValues: fieldValues ?? this.fieldValues,
      fieldFiles: nextFiles,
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
        isLoadingSchema,
        fieldValues,
        fieldFiles.map((key, file) => MapEntry(key, file.path)),
      ];
}

class ServiceRequestCubit extends Cubit<ServiceRequestState> {
  ServiceRequestCubit({
    required ServiceItem service,
    required CreateOrderUseCase createOrderUseCase,
    GetServiceByIdUseCase? getServiceByIdUseCase,
    ImagePicker? picker,
  })  : _createOrderUseCase = createOrderUseCase,
        _getServiceByIdUseCase = getServiceByIdUseCase,
        _picker = picker ?? ImagePicker(),
        super(ServiceRequestState(service: service)) {
    debugPrint(
      '[OrderFlow] Form opened → no API request (serviceId=${service.id})',
    );
    _hydrateSchema();
  }

  final CreateOrderUseCase _createOrderUseCase;
  final GetServiceByIdUseCase? _getServiceByIdUseCase;
  final ImagePicker _picker;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, int> _debugControllerIdentities = {};
  int _debugRenderSeq = 0;

  static const List<int> sessionOptions = ServiceRequestState.sessionOptions;

  static const String _debugPrefix = '[OrderFlowDebug]';

  String _debugControllerId(TextEditingController? controller) {
    if (controller == null) return 'none';
    return 'hash=${identityHashCode(controller)}';
  }

  String _debugTextMeta(String? text) {
    final value = text ?? '';
    return 'len=${value.length} empty=${value.trim().isEmpty}';
  }

  void debugLogFormRebuild({required String reason}) {
    _debugRenderSeq++;
    debugPrint(
      '$_debugPrefix rebuild seq=$_debugRenderSeq reason=$reason '
      'controllerCount=${_controllers.length} '
      'fieldValueKeys=${state.fieldValues.keys.toList()} '
      'isLoadingSchema=${state.isLoadingSchema} canSubmit=${state.canSubmit}',
    );
  }

  void debugLogFieldRender({
    required ServiceFormField field,
    required String widgetKind,
    required TextEditingController? controller,
  }) {
    final id = field.instanceId;
    final previousHash = _debugControllerIdentities[id];
    final currentHash =
        controller == null ? null : identityHashCode(controller);
    final status = controller == null
        ? 'no-controller'
        : (previousHash == null
            ? 'first-bind'
            : (previousHash == currentHash
                ? 'preserved'
                : 'RECREATED'));
    if (previousHash != null &&
        currentHash != null &&
        previousHash != currentHash) {
      debugPrint(
        '$_debugPrefix OVERWRITE controller identity changed '
        'id=$id key=${field.key} from=hash=$previousHash to=hash=$currentHash',
      );
    }
    if (currentHash != null) {
      _debugControllerIdentities[id] = currentHash;
    }
    final sameKeyFields = state.service.requestFormFields
        .where((item) => item.key == field.key)
        .map((item) => item.instanceId)
        .toList();
    debugPrint(
      '$_debugPrefix render field id=$id schemaId=${field.schemaId} '
      'key=${field.key} label=${field.label} type=${field.type} '
      'required=${field.required} widget=$widgetKind '
      'controller=${_debugControllerId(controller)} lifecycle=$status '
      '${_debugTextMeta(controller?.text)} '
      'stateInstance=${_debugTextMeta(state.fieldValues[id])} '
      'stateKey=${_debugTextMeta(state.fieldValues[field.key])} '
      'sameKeyInstanceIds=$sameKeyFields',
    );
  }

  void debugLogTyped(ServiceFormField field) {
    final controller = _controllers[field.instanceId];
    debugPrint(
      '$_debugPrefix typed id=${field.instanceId} key=${field.key} '
      'controller=${_debugControllerId(controller)} '
      '${_debugTextMeta(controller?.text)}',
    );
  }

  void debugLogSubmitSnapshot(String phase) {
    debugPrint('$_debugPrefix submit snapshot phase=$phase');
    for (final field in state.service.requestFormFields) {
      final controller = _controllers[field.instanceId];
      final fromController = controller?.text;
      final fromInstance = state.fieldValues[field.instanceId];
      final fromKey = state.fieldValues[field.key];
      final resolved = state._schemaValue(field);
      final source = controller != null
          ? 'controller'
          : (fromInstance != null
              ? 'fieldValues[instanceId]'
              : (fromKey != null ? 'fieldValues[key]' : 'none'));
      final file = state.fieldFiles[field.instanceId];
      debugPrint(
        '$_debugPrefix submit field id=${field.instanceId} '
        'key=${field.key} required=${field.required} type=${field.type} '
        'controller=${_debugControllerId(controller)} '
        'controllerMeta=${_debugTextMeta(fromController)} '
        'stateInstanceMeta=${_debugTextMeta(fromInstance)} '
        'stateKeyMeta=${_debugTextMeta(fromKey)} '
        'fileNameMeta=${_debugTextMeta(file?.name)} '
        'hasFile=${file != null} '
        'resolvedEmpty=${resolved == null} source=$source',
      );
    }
    final orphans = _controllers.keys
        .where(
          (id) => state.service.requestFormFields.every(
            (field) => field.instanceId != id,
          ),
        )
        .toList();
    if (orphans.isNotEmpty) {
      debugPrint(
        '$_debugPrefix submit orphan controllers=$orphans '
        '(schema instanceIds changed; values may be unread)',
      );
    }
  }

  TextEditingController controllerFor(ServiceFormField field) {
    final id = field.instanceId;
    final existing = _controllers[id];
    if (existing != null) {
      debugPrint(
        '$_debugPrefix controller reused id=$id key=${field.key} '
        'controller=${_debugControllerId(existing)} '
        '${_debugTextMeta(existing.text)}',
      );
      return existing;
    }
    final seed = state.fieldValueFor(field);
    final created = TextEditingController(text: seed);
    _controllers[id] = created;
    debugPrint(
      '$_debugPrefix controller created id=$id key=${field.key} '
      'controller=${_debugControllerId(created)} '
      'seed=${_debugTextMeta(seed)} mapSize=${_controllers.length}',
    );
    return created;
  }

  void syncControllersIntoState() {
    if (_controllers.isEmpty) {
      debugPrint('$_debugPrefix sync skipped reason=no-controllers');
      return;
    }
    final next = Map<String, String>.from(state.fieldValues);
    var changed = false;
    for (final entry in _controllers.entries) {
      final previous = next[entry.key];
      final incoming = entry.value.text;
      if (previous == incoming) {
        debugPrint(
          '$_debugPrefix sync unchanged id=${entry.key} '
          '${_debugTextMeta(incoming)}',
        );
        continue;
      }
      final overwriteEmptyNonEmpty =
          (previous != null && previous.trim().isNotEmpty) &&
              incoming.trim().isEmpty;
      debugPrint(
        '$_debugPrefix sync write id=${entry.key} '
        'fromState=${_debugTextMeta(previous)} '
        'fromController=${_debugTextMeta(incoming)} '
        'overwriteNonEmptyWithEmpty=$overwriteEmptyNonEmpty '
        'controller=${_debugControllerId(entry.value)}',
      );
      next[entry.key] = incoming;
      changed = true;
    }
    if (!changed) {
      debugPrint('$_debugPrefix sync no state emit');
      return;
    }
    emit(state.copyWith(fieldValues: next, clearFailure: true));
  }

  @override
  Future<void> close() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    return super.close();
  }

  Future<void> _hydrateSchema() async {
    final useCase = _getServiceByIdUseCase;
    final id = state.service.id;
    if (useCase == null || id.isEmpty) return;
    final beforeIds = state.service.requestFormFields
        .map((field) => 'id=${field.instanceId} key=${field.key}')
        .toList();
    debugPrint('$_debugPrefix hydrate start beforeFields=$beforeIds');
    emit(state.copyWith(isLoadingSchema: true, clearFailure: true));
    final result = await useCase(id);
    if (isClosed) return;
    result.fold(
      onFailure: (_) {
        debugPrint('$_debugPrefix hydrate failed; keeping list schema');
        emit(state.copyWith(isLoadingSchema: false));
      },
      onSuccess: (service) {
        final afterIds = service.requestFormFields
            .map((field) => 'id=${field.instanceId} key=${field.key}')
            .toList();
        debugPrint(
          '[OrderFlow] Service schema loaded fields='
          '${service.requestFormFields.map((f) => 'id=${f.instanceId} key=${f.key} type=${f.type} req=${f.required}').toList()}',
        );
        debugPrint(
          '$_debugPrefix hydrate success afterFields=$afterIds '
          'existingControllerIds=${_controllers.keys.toList()}',
        );
        final keepListSchema = service.id.isEmpty ||
            (service.requestFormFields.isEmpty &&
                state.service.requestFormFields.isNotEmpty);
        if (keepListSchema) {
          debugPrint(
            '$_debugPrefix hydrate ignored empty/invalid detail payload',
          );
          emit(state.copyWith(isLoadingSchema: false));
          return;
        }
        emit(
          state.copyWith(
            service: service,
            isLoadingSchema: false,
          ),
        );
      },
    );
  }

  void setFieldValue(String key, String value) {
    debugPrint(
      '$_debugPrefix setFieldValue id=$key ${_debugTextMeta(value)}',
    );
    debugPrint(
      '[OrderFlow] Form changed → local state only '
      '(id=$key empty=${value.trim().isEmpty})',
    );
    final next = Map<String, String>.from(state.fieldValues)..[key] = value;
    emit(state.copyWith(fieldValues: next, clearFailure: true));
  }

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

  Future<void> pickFieldFile(ServiceFormField field) async {
    emit(state.copyWith(isPickingFile: true, clearPickError: true));
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'zip',
          'rar',
          'png',
          'jpg',
          'jpeg',
          'webp',
        ],
      );
      if (isClosed) return;
      final path = picked?.path;
      if (path == null || path.isEmpty) {
        emit(state.copyWith(isPickingFile: false));
        return;
      }
      final file = XFile(path, name: picked!.name);
      attachFieldFile(field, file);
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

  void attachFieldFile(ServiceFormField field, XFile file) {
    debugPrint(
      '$_debugPrefix file picked id=${field.instanceId} key=${field.key} '
      '${_debugTextMeta(file.name)}',
    );
    final nextFiles = Map<String, XFile>.from(state.fieldFiles)
      ..[field.instanceId] = file;
    final nextValues = Map<String, String>.from(state.fieldValues)
      ..[field.instanceId] = file.name;
    emit(
      state.copyWith(
        fieldFiles: nextFiles,
        fieldValues: nextValues,
        uploadedFile: state.uploadedFile ?? file,
        isPickingFile: false,
        clearPickError: true,
      ),
    );
  }

  void clearFieldFile(ServiceFormField field) {
    debugPrint(
      '$_debugPrefix file cleared id=${field.instanceId} key=${field.key}',
    );
    final nextValues = Map<String, String>.from(state.fieldValues)
      ..remove(field.instanceId);
    emit(
      state.copyWith(
        fieldValues: nextValues,
        clearFieldFileId: field.instanceId,
        clearPickError: true,
      ),
    );
  }

  /// Builds request payload from local form state — no network.
  /// Keys match `requestFormFieldsSchema` exactly (phase-006 / phase-007).
  Map<String, dynamic>? buildRequestFields() {
    syncControllersIntoState();
    debugPrint('[OrderFlow] schema values meta=${_schemaValueMeta()}');
    if (!state.isFormValid) return null;
    final schema = state.service.requestFormFields;
    if (schema.isNotEmpty) {
      final fields = _fieldsFromSchema();
      if (fields == null) return null;
      debugPrint('[OrderFlow] requestFields keys=${fields.keys.toList()}');
      debugPrint('[OrderFlow] requestFields meta=${_payloadMeta(fields)}');
      return fields;
    }
    final fallback = _fallbackFields();
    debugPrint('[OrderFlow] requestFields keys=${fallback.keys.toList()}');
    debugPrint('[OrderFlow] requestFields meta=${_payloadMeta(fallback)}');
    return fallback;
  }

  Map<String, dynamic>? _fieldsFromSchema() {
    final fields = <String, dynamic>{};
    for (final entry in state.service.requestFormFieldsByKey.entries) {
      final instances = entry.value.toList();
      if (instances.isEmpty) continue;
      Object? chosen;
      String? chosenId;
      for (final field in instances) {
        final value = state._schemaValue(field);
        final empty = value == null ||
            (value is String && value.trim().isEmpty);
        debugPrint(
          '$_debugPrefix payload consider id=${field.instanceId} '
          'key=${field.key} required=${field.required} '
          '${_debugTextMeta(value is String ? value : (empty ? '' : 'non-string'))} '
          'empty=$empty source=state._schemaValue',
        );
        if (empty) {
          debugPrint(
            '$_debugPrefix payload skip-instance id=${field.instanceId} '
            'key=${field.key} reason=empty-value',
          );
          continue;
        }
        chosen = value;
        chosenId = field.instanceId;
        break;
      }
      final required = instances.any((field) => field.required);
      if (required && chosen == null) {
        debugPrint(
          '$_debugPrefix payload abort key=${entry.key} '
          'reason=required-key-empty instanceIds='
          '${instances.map((field) => field.instanceId).toList()}',
        );
        return null;
      }
      if (chosen == null) {
        debugPrint(
          '$_debugPrefix payload skip key=${entry.key} '
          'reason=optional-empty instanceIds='
          '${instances.map((field) => field.instanceId).toList()}',
        );
        continue;
      }
      debugPrint(
        '$_debugPrefix payload include key=${entry.key} fromId=$chosenId '
        'empty=${_isEmptyPayloadValue(chosen)}',
      );
      fields[entry.key] = chosen;
    }
    return fields;
  }

  List<String> _schemaValueMeta() {
    return state.service.requestFormFields
        .map(
          (field) =>
              'id=${field.instanceId} key=${field.key} req=${field.required} '
              'empty=${state._schemaValue(field) == null}',
        )
        .toList();
  }

  List<String> _payloadMeta(Map<String, dynamic> fields) {
    return fields.entries
        .map((entry) => '${entry.key}:empty=${_isEmptyPayloadValue(entry.value)}')
        .toList();
  }

  bool _isEmptyPayloadValue(Object? value) {
    if (value == null) return true;
    if (value is String) return value.trim().isEmpty;
    return false;
  }

  Map<String, dynamic> _fallbackFields() {
    switch (state.service.formType) {
      case ServiceFormType.customQuote:
      case ServiceFormType.thesis:
        final text = state.description.trim();
        return {
          'description': text,
          'topic': text,
          'notes': text,
          'ملاحظات': text,
        };
      case ServiceFormType.lessons:
        return {
          'subject': state.subject.trim(),
          'level': state.level.trim(),
          'sessions': state.sessions,
          'sessionCount': state.sessions,
        };
    }
  }

  List<OrderCreateFile> _pickedCreateFiles() {
    final files = <OrderCreateFile>[];
    for (final entry in state.fieldFiles.entries) {
      final field = state.service.requestFormFields
          .where((item) => item.instanceId == entry.key)
          .firstOrNull;
      files.add(
        OrderCreateFile(
          path: entry.value.path,
          filename: entry.value.name,
          fieldKey: field?.key.isNotEmpty == true ? field!.key : 'file',
        ),
      );
    }
    if (state.uploadedFile != null &&
        files.every((file) => file.path != state.uploadedFile!.path)) {
      files.add(
        OrderCreateFile(
          path: state.uploadedFile!.path,
          filename: state.uploadedFile!.name,
        ),
      );
    }
    return files;
  }

  OrderCreateFile? attachmentFromPickedFile() {
    final files = _pickedCreateFiles();
    return files.isEmpty ? null : files.first;
  }

  List<OrderCreateFile> extraAttachmentsFromPickedFiles() {
    final files = _pickedCreateFiles();
    if (files.length < 2) return const [];
    return files.sublist(1);
  }

  /// Quote requests are created on this explicit final submit (no receipt step).
  Future<OrderItem?> submitQuoteRequest() async {
    debugPrint('[OrderFlow] Final submit clicked (quote service)');
    debugPrint('$_debugPrefix submit pressed isQuote=${state.service.isQuote}');
    debugLogSubmitSnapshot('before-sync');
    if (state.isSubmitting) {
      debugPrint('[OrderFlow] Duplicate submit ignored');
      debugPrint('$_debugPrefix submit abort reason=already-submitting');
      return null;
    }
    if (state.createdOrder != null) {
      debugPrint('[OrderFlow] Reusing existing order id=${state.createdOrder!.id}');
      debugPrint('$_debugPrefix submit abort reason=existing-order');
      return state.createdOrder;
    }
    syncControllersIntoState();
    debugLogSubmitSnapshot('after-sync');
    if (!state.isFormValid || !state.service.isQuote) {
      debugPrint('[OrderFlow] Validation failed after sync');
      debugPrint(
        '$_debugPrefix submit abort reason=validation '
        'isFormValid=${state.isFormValid} isQuote=${state.service.isQuote}',
      );
      return null;
    }

    debugPrint('[OrderFlow] Validation passed');
    debugPrint('[OrderFlow] schema values meta=${_schemaValueMeta()}');
    final fields = buildRequestFields();
    if (fields == null) {
      debugPrint('[OrderFlow] Validation failed → empty request fields');
      debugPrint('[OrderFlow] schema values meta=${_schemaValueMeta()}');
      debugPrint('$_debugPrefix submit abort reason=payload-null');
      return null;
    }
    debugPrint('[OrderFlow] requestFields keys=${fields.keys.toList()}');
    debugPrint('[OrderFlow] requestFields meta=${_payloadMeta(fields)}');

    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    debugPrint('[OrderFlow] Creating order → POST');
    debugPrint(
      '$_debugPrefix before POST serviceId=${state.service.id} '
      'keys=${fields.keys.toList()} meta=${_payloadMeta(fields)} '
      'hasFile=${attachmentFromPickedFile() != null} '
      'extraFiles=${extraAttachmentsFromPickedFiles().length}',
    );
    try {
      final result = await _createOrderUseCase(
        type: 'service',
        serviceId: state.service.id,
        requestFields: fields,
        attachment: attachmentFromPickedFile(),
        extraAttachments: extraAttachmentsFromPickedFiles(),
      );

      if (isClosed) return null;
      return result.fold(
        onFailure: (failure) {
          debugPrint(
            '$_debugPrefix POST failed type=${failure.runtimeType} '
            'message=${failure.message}',
          );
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
