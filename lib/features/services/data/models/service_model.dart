import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

class ServiceModel extends ServiceItem {
  const ServiceModel({
    required super.id,
    required super.titleKey,
    required super.imageAsset,
    required super.descriptionKey,
    required super.pricingType,
    required super.formType,
    required super.detailsCtaKey,
    super.listPrice,
    super.startingPrice,
    super.infoBoxKey,
    super.detailRows,
    super.formTitleKey,
    super.formSubmitKey,
    super.descriptionLabelKey,
    super.descriptionHintKey,
    super.uploadLabelKey,
    super.uploadHintTitleKey,
    super.organizationId,
    super.requestFormFields,
    super.tutoringMaterials,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    json = _unwrapServicePayload(json);
    final pricingRaw = (json['pricingType'] ?? '').toString().trim();
    final pricingType = _parsePricingType(pricingRaw, json);

    final schema = json['requestFormFieldsSchema'] ??
        json['requestFieldsSchema'] ??
        json['formSchema'] ??
        json['formFields'];
    debugPrint(
      '[ServicesDebug] raw requestFormFieldsSchema='
      '${_schemaDebug(schema)}',
    );
    final requestFormFields = _parseSchema(schema);

    final formType = _inferFormType(pricingType, requestFormFields);
    final fixedPrice = json['fixedPrice'];
    final priceFrom = json['priceFrom'];
    final defaultPrice = json['defaultPrice'];
    final priceStr = fixedPrice != null
        ? _formatPrice(fixedPrice)
        : (priceFrom != null
            ? _formatPrice(priceFrom)
            : (defaultPrice != null ? _formatPrice(defaultPrice) : null));

    final image = (json['coverImageUrl'] ?? json['imageUrl'] ?? '').toString();
    final title = _parseTitle(json);
    final description = (json['description'] ?? '').toString();

    final detailRows = <ServiceDetailRow>[
      if ((json['deliveryTimeText'] ?? '').toString().isNotEmpty)
        ServiceDetailRow(
          labelKey: 'service_row_expected_duration',
          valueKey: json['deliveryTimeText'].toString(),
        ),
      if ((json['deliveryFormatText'] ?? '').toString().isNotEmpty)
        ServiceDetailRow(
          labelKey: 'service_row_delivery_format',
          valueKey: json['deliveryFormatText'].toString(),
        ),
      if ((json['levelsText'] ?? '').toString().isNotEmpty)
        ServiceDetailRow(
          labelKey: 'service_row_levels',
          valueKey: json['levelsText'].toString(),
        ),
      if ((json['sessionModeText'] ?? '').toString().isNotEmpty)
        ServiceDetailRow(
          labelKey: 'service_row_session_mode',
          valueKey: json['sessionModeText'].toString(),
        ),
      if (priceStr != null)
        ServiceDetailRow(
          labelKey: 'service_row_price',
          valueKey: priceStr,
        ),
    ];

    final isQuote = pricingType == ServicePricingType.quote;
    final organizationIdRaw = json['organizationId']?.toString().trim();
    final organizationId =
        (organizationIdRaw == null || organizationIdRaw.isEmpty)
            ? null
            : organizationIdRaw;

    debugPrint(
      '[ServicesDebug] fromJson id=${json['_id'] ?? json['id']} '
      'organizationId=$organizationId '
      'isMarketplace=${organizationId == null} '
      'rawTitle=${json['title']} rawName=${json['name']} '
      'parsedTitle="$title" pricingRaw="$pricingRaw" → $pricingType '
      'formFields=${requestFormFields.map((f) => 'id=${f.instanceId} key=${f.key} type=${f.type} req=${f.required}').toList()}',
    );

    return ServiceModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      titleKey: title,
      imageAsset: AppRemoteImage.resolveSrc(
        image,
        placeholder: AssetsManager.serviceUniversityProjects,
      ),
      descriptionKey: description,
      pricingType: pricingType,
      formType: formType,
      detailsCtaKey: isQuote
          ? 'service_cta_send_request_details'
          : 'service_cta_order_now',
      listPrice: priceStr,
      startingPrice: priceFrom != null
          ? _formatPrice(priceFrom)
          : priceStr,
      infoBoxKey: isQuote ? (description.isEmpty ? null : description) : null,
      detailRows: detailRows,
      formTitleKey: isQuote
          ? 'service_custom_request_title'
          : 'service_request_title',
      formSubmitKey: isQuote
          ? 'service_cta_send_request'
          : 'service_request_continue_payment',
      descriptionLabelKey: _schemaLabel(
            requestFormFields,
            const [
              'topic',
              'description',
              'title',
              'thesisTitle',
              'notes',
              'note',
              'comments',
              'ملاحظات',
            ],
          ) ??
          _firstTextLabel(requestFormFields) ??
          (formType == ServiceFormType.thesis
              ? 'service_form_thesis_title_label'
              : (formType == ServiceFormType.customQuote
                  ? 'service_form_specialty_label'
                  : null)),
      descriptionHintKey: formType == ServiceFormType.thesis
          ? 'service_form_thesis_title_hint'
          : (formType == ServiceFormType.customQuote
              ? 'service_form_specialty_hint'
              : null),
      uploadLabelKey: formType == ServiceFormType.lessons
          ? null
          : 'service_form_upload_instructions_label',
      uploadHintTitleKey: formType == ServiceFormType.lessons
          ? null
          : 'service_form_upload_instructions_title',
      organizationId: organizationId,
      requestFormFields: requestFormFields,
      tutoringMaterials: _parseTutoringMaterials(json['tutoringMaterials']),
    );
  }

  /// Detail endpoints may wrap the service (`data.service`) or, if pricing
  /// was not awaited, return only `{ tutoringMaterials }` with no `_id`.
  static Map<String, dynamic> _unwrapServicePayload(Map<String, dynamic> json) {
    final nested = json['service'];
    if (nested is Map) {
      final nestedMap = Map<String, dynamic>.from(nested);
      final hasOwnId = (json['_id'] ?? json['id']) != null;
      if (!hasOwnId &&
          (nestedMap['_id'] != null || nestedMap['id'] != null)) {
        return {
          ...nestedMap,
          if (json['tutoringMaterials'] != null)
            'tutoringMaterials': json['tutoringMaterials'],
        };
      }
    }
    return json;
  }

  /// Marketplace services use `title`; organization services use `name`.
  static String _parseTitle(Map<String, dynamic> json) {
    for (final key in const [
      'title',
      'name',
      'titleAr',
      'titleEn',
      'nameAr',
      'nameEn',
    ]) {
      final value = json[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return '';
  }

  static ServicePricingType _parsePricingType(
    String pricingRaw,
    Map<String, dynamic> json,
  ) {
    switch (pricingRaw) {
      case 'quote':
        return ServicePricingType.quote;
      case 'fixed':
      case 'per_session':
        return ServicePricingType.fixed;
      default:
        // Organization schema often omits pricingType but has defaultPrice.
        if (json['fixedPrice'] != null ||
            json['priceFrom'] != null ||
            json['defaultPrice'] != null) {
          return ServicePricingType.fixed;
        }
        return ServicePricingType.quote;
    }
  }

  static List<ServiceFormField> _parseSchema(dynamic schema) {
    final maps = _schemaMaps(schema);
    return [
      for (var i = 0; i < maps.length; i++) _parseFormField(maps[i], i),
    ].where((field) => field.key.isNotEmpty).toList();
  }

  static List<Map<String, dynamic>> _schemaMaps(dynamic schema) {
    if (schema == null) return const [];
    if (schema is List) {
      return schema
          .map(_schemaItemToMap)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (schema is Map) {
      final nested = schema['fields'] ??
          schema['items'] ??
          schema['schema'] ??
          schema['requestFormFieldsSchema'];
      if (nested != null && nested != schema) return _schemaMaps(nested);
      return schema.entries
          .map((entry) {
            final value = entry.value;
            if (value is Map) {
              final map = Map<String, dynamic>.from(value);
              map.putIfAbsent('key', () => entry.key.toString());
              return map;
            }
            if (value == null) return null;
            return <String, dynamic>{
              'key': entry.key.toString(),
              'label': value.toString(),
              'type': 'text',
            };
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const [];
  }

  static List<TutoringMaterialItem> _parseTutoringMaterials(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final instructor = map['instructorId'];
          var instructorName = '';
          if (instructor is Map) {
            instructorName = (instructor['fullName'] ?? instructor['name'] ?? '')
                .toString();
          }
          return TutoringMaterialItem(
            id: (map['_id'] ?? map['id'] ?? '').toString(),
            title: (map['title'] ?? '').toString(),
            fileUrl: (map['fileUrl'] ?? '').toString(),
            fileName: (map['fileName'] ?? '').toString(),
            subject: (map['subject'] ?? '').toString(),
            instructorName: instructorName,
          );
        })
        .where((item) => item.fileUrl.isNotEmpty)
        .toList();
  }

  static Map<String, dynamic>? _schemaItemToMap(dynamic item) {
    if (item is Map) return Map<String, dynamic>.from(item);
    if (item is String && item.trim().isNotEmpty) {
      return {'key': item.trim(), 'label': item.trim(), 'type': 'text'};
    }
    return null;
  }

  static String _schemaDebug(dynamic schema) {
    try {
      return jsonEncode(schema);
    } catch (_) {
      return schema.toString();
    }
  }

  static ServiceFormField _parseFormField(
    Map<String, dynamic> json,
    int index,
  ) {
    final label = (json['label'] ??
            json['labelAr'] ??
            json['title'] ??
            json['placeholder'] ??
            '')
        .toString()
        .trim();
    // POST key is `key` (phase-006/007). Do not use Mongo `id`/`_id` or label
    // while a real key/name exists — labels can repeat across fields.
    final key = _normalizeKey(
          _firstNonEmpty(json, const [
            'key',
            'fieldKey',
            'name',
            'slug',
          ]) ??
              (label.isNotEmpty ? label : ''),
        );
    final schemaId = _firstNonEmpty(json, const ['_id', 'id', 'fieldId']) ??
        '$index::$key';
    return ServiceFormField(
      key: key,
      schemaId: schemaId,
      type: (json['type'] ?? json['inputType'] ?? json['fieldType'] ?? 'text')
          .toString()
          .trim(),
      required: _parseRequired(json['required'] ?? json['isRequired']),
      label: label,
      options: _parseOptions(
        json['options'] ?? json['choices'] ?? json['values'],
      ),
    );
  }

  static String _normalizeKey(String key) =>
      key.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String? _firstNonEmpty(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  static bool _parseRequired(dynamic raw) {
    if (raw == true || raw == 1 || raw == 'true') return true;
    return false;
  }

  static List<String> _parseOptions(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((item) {
          if (item is Map) {
            return (item['label'] ?? item['value'] ?? item['name'] ?? '')
                .toString()
                .trim();
          }
          return item.toString().trim();
        })
        .where((value) => value.isNotEmpty)
        .toList();
  }

  static String? _schemaLabel(
    List<ServiceFormField> fields,
    List<String> keys,
  ) {
    for (final field in fields) {
      if (keys.contains(field.key) && field.label.isNotEmpty) {
        return field.label;
      }
    }
    return null;
  }

  static String? _firstTextLabel(List<ServiceFormField> fields) {
    for (final field in fields) {
      if (!field.isFile && field.label.isNotEmpty) return field.label;
    }
    return null;
  }

  static ServiceFormType _inferFormType(
    ServicePricingType pricing,
    List<ServiceFormField> fields,
  ) {
    final keys = fields.map((f) => f.key).toSet();
    final types = fields.map((f) => f.type).toSet();
    if (keys.contains('subject') ||
        keys.contains('level') ||
        keys.contains('sessions')) {
      return ServiceFormType.lessons;
    }
    if (pricing == ServicePricingType.quote) {
      return ServiceFormType.customQuote;
    }
    if (types.contains('file')) return ServiceFormType.thesis;
    return ServiceFormType.customQuote;
  }

  static String _formatPrice(dynamic value) {
    if (value is num) return value.toStringAsFixed(2);
    return value.toString();
  }
}
