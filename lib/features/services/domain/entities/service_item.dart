enum ServicePricingType { quote, fixed }

enum ServiceFormType {
  /// Description textarea + optional file upload (projects / powerpoint / registration).
  customQuote,

  /// Thesis title + file upload → payment.
  thesis,

  /// Subject, level, sessions → payment.
  lessons,
}

class ServiceFormField {
  const ServiceFormField({
    required this.key,
    this.schemaId = '',
    this.type = 'text',
    this.required = false,
    this.label = '',
    this.options = const [],
  });

  /// Backend `requestFields` map key (`f.key`). Never a display label fallback
  /// when a real key exists.
  final String key;

  /// Unique schema instance id (`_id` / `id`). Used for controllers/state so
  /// two fields that share a label (or even a key) stay independent.
  final String schemaId;
  final String type;
  final bool required;
  final String label;
  final List<String> options;

  /// Stable local storage id. Prefers schema `_id` so duplicate labels don't
  /// overwrite each other; falls back to the backend key.
  String get instanceId => schemaId.isNotEmpty ? schemaId : key;

  bool get isFile {
    final normalized = type.toLowerCase();
    return normalized == 'file' ||
        normalized == 'image' ||
        normalized == 'upload';
  }

  bool get isNumber {
    final normalized = type.toLowerCase();
    final key = this.key.toLowerCase();
    return normalized == 'number' ||
        key == 'sessions' ||
        key == 'sessioncount' ||
        key == 'session_count';
  }

  bool get isDate {
    final normalized = type.toLowerCase();
    if (normalized == 'date' ||
        normalized == 'datetime' ||
        normalized == 'datetime-local') {
      return true;
    }
    final key = this.key.toLowerCase();
    final label = this.label.toLowerCase();
    return key == 'date' ||
        key.endsWith('_date') ||
        key.startsWith('date_') ||
        key.contains('deadline') ||
        key.contains('موعد') ||
        key.contains('تاريخ') ||
        label.contains('تاريخ') ||
        label.contains('موعد');
  }

  bool get isLongText {
    final normalized = type.toLowerCase();
    final key = this.key.toLowerCase();
    return normalized == 'textarea' ||
        key.contains('note') ||
        key.contains('desc') ||
        key.contains('topic') ||
        key.contains('ملاحظ') ||
        key.contains('مطلوب') ||
        key.contains('وصف');
  }

  String get displayLabel => label.isNotEmpty ? label : key;
}

class ServiceDetailRow {
  const ServiceDetailRow({
    required this.labelKey,
    required this.valueKey,
  });

  final String labelKey;
  final String valueKey;
}

class TutoringMaterialItem {
  const TutoringMaterialItem({
    required this.id,
    required this.title,
    required this.fileUrl,
    this.fileName = '',
    this.subject = '',
    this.instructorName = '',
  });

  final String id;
  final String title;
  final String fileUrl;
  final String fileName;
  final String subject;
  final String instructorName;
}

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.titleKey,
    required this.imageAsset,
    required this.descriptionKey,
    required this.pricingType,
    required this.formType,
    required this.detailsCtaKey,
    this.listPrice,
    this.startingPrice,
    this.infoBoxKey,
    this.detailRows = const [],
    this.formTitleKey = 'service_request_title',
    this.formSubmitKey = 'service_request_continue_payment',
    this.descriptionLabelKey,
    this.descriptionHintKey,
    this.uploadLabelKey,
    this.uploadHintTitleKey,
    this.organizationId,
    this.requestFormFields = const [],
    this.tutoringMaterials = const [],
  });

  final String id;
  final String titleKey;
  final String imageAsset;
  final String descriptionKey;
  final ServicePricingType pricingType;
  final ServiceFormType formType;
  final String detailsCtaKey;
  /// Price shown on the services grid card (may differ from footer).
  final String? listPrice;
  final String? startingPrice;
  final String? infoBoxKey;
  final List<ServiceDetailRow> detailRows;
  final String formTitleKey;
  final String formSubmitKey;
  final String? descriptionLabelKey;
  final String? descriptionHintKey;
  final String? uploadLabelKey;
  final String? uploadHintTitleKey;

  /// Present on organization-catalog services; absent on academy marketplace.
  final String? organizationId;

  /// Backend `requestFormFieldsSchema` — keys like `topic` must be posted as-is.
  final List<ServiceFormField> requestFormFields;
  final List<TutoringMaterialItem> tutoringMaterials;

  /// Groups schema rows by the backend POST key (`f.key`).
  Map<String, List<ServiceFormField>> get requestFormFieldsByKey {
    final byKey = <String, List<ServiceFormField>>{};
    for (final field in requestFormFields) {
      if (field.key.isEmpty) continue;
      byKey.putIfAbsent(field.key, () => []).add(field);
    }
    return byKey;
  }

  /// One row per backend POST key. `required` is true if any instance is.
  List<ServiceFormField> get uniqueRequestFormFields {
    return requestFormFieldsByKey.entries.map((entry) {
      final fields = entry.value;
      final first = fields.first;
      return ServiceFormField(
        key: entry.key,
        schemaId: first.schemaId,
        type: first.type,
        required: fields.any((field) => field.required),
        label: first.label,
        options: first.options,
      );
    }).toList();
  }

  bool get isQuote => pricingType == ServicePricingType.quote;

  /// Academy marketplace product flow (dashboard services screen).
  bool get isMarketplaceService {
    final orgId = organizationId?.trim();
    return orgId == null || orgId.isEmpty;
  }
}
