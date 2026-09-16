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
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final pricingRaw = (json['pricingType'] ?? '').toString().trim();
    final pricingType = _parsePricingType(pricingRaw, json);

    final schema = json['requestFormFieldsSchema'] ??
        json['requestFieldsSchema'] ??
        json['formFields'];
    final rawFields = schema is List
        ? schema.whereType<Map>().map(Map<String, dynamic>.from).toList()
        : <Map<String, dynamic>>[];
    final requestFormFields = rawFields
        .map(_parseFormField)
        .where((field) => field.key.isNotEmpty)
        .toList();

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
      'formFields=${requestFormFields.map((f) => f.key).toList()}',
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
            const ['topic', 'description', 'title', 'thesisTitle'],
          ) ??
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
    );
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

  static ServiceFormField _parseFormField(Map<String, dynamic> json) {
    return ServiceFormField(
      key: (json['key'] ?? json['name'] ?? json['id'] ?? '').toString().trim(),
      type: (json['type'] ?? json['inputType'] ?? 'text').toString().trim(),
      required: json['required'] == true || json['isRequired'] == true,
      label: (json['label'] ?? json['labelAr'] ?? json['title'] ?? '')
          .toString()
          .trim(),
    );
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
