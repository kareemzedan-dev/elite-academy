import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';

class OrderModel extends OrderItem {
  const OrderModel({
    required super.id,
    required super.kind,
    required super.status,
    required super.titleKey,
    required super.imageAsset,
    required super.date,
    super.courseId,
    super.totalPrice,
    super.descriptionKey,
    super.descriptionSectionKey,
    super.attachment,
    super.deliveryAttachment,
    super.infoNoteKey,
    super.freeEditsRemaining,
    super.detailsCtaKey,
    super.discountAmount,
    super.couponCode,
    super.hasPaymentReceipt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] ?? '').toString();
    final kind = type == 'service' ? OrderKind.service : OrderKind.course;
    final statusRaw = (json['status'] ?? '').toString();
    final freeEdits = json['freeEditRequests'];
    final freeEditList = freeEdits is List ? freeEdits : const [];
    final hasPendingEdit = freeEditList.any((e) {
      if (e is! Map) return false;
      return (e['status'] ?? '').toString() == 'pending_review';
    });

    final course = json['course'];
    final service = json['service'];
    final courseMap =
        course is Map ? Map<String, dynamic>.from(course) : null;
    final serviceMap =
        service is Map ? Map<String, dynamic>.from(service) : null;

    final title = (json['title'] ??
            courseMap?['title'] ??
            serviceMap?['title'] ??
            json['orderNumber'] ??
            '')
        .toString();

    final image = (courseMap?['thumbnailUrl'] ??
            serviceMap?['coverImageUrl'] ??
            '')
        .toString();

    final attachments = json['attachments'];
    final attachmentList = attachments is List
        ? attachments.whereType<Map>().map(Map<String, dynamic>.from).toList()
        : <Map<String, dynamic>>[];

    OrderAttachment? reference;
    OrderAttachment? deliverable;
    for (final a in attachmentList) {
      final kindName = (a['kind'] ?? '').toString();
      final rawUrl = (a['fileUrl'] ?? a['url'] ?? a['path'])?.toString();
      final mapped = OrderAttachment(
        name: (a['fileName'] ?? a['name'] ?? 'file').toString(),
        sizeLabel: _sizeLabel(a['fileSizeKB']),
        url: rawUrl,
      );
      if (kindName == 'deliverable') {
        deliverable = mapped;
      } else if (kindName == 'reference' || reference == null) {
        reference = mapped;
      }
    }

    final requestFields = json['requestFields'];
    final fieldsMap = requestFields is Map
        ? Map<String, dynamic>.from(requestFields)
        : null;
    final description = fieldsMap == null
        ? null
        : () {
            final direct = (fieldsMap['description'] ??
                    fieldsMap['thesisTitle'] ??
                    fieldsMap['title'])
                ?.toString();
            if (direct != null && direct.isNotEmpty) return direct;
            for (final value in fieldsMap.values) {
              if (value is String && value.trim().isNotEmpty) return value;
            }
            return null;
          }();

    final price = json['quotedPrice'] ?? json['price'];
    final freeEditsRemaining = json['freeEditsRemaining'] as num? ??
        (json['freeEditsAllowance'] as num?);
    final discountRaw = json['discountAmount'];
    final discountAmount = discountRaw is num
        ? discountRaw.toDouble()
        : double.tryParse(discountRaw?.toString() ?? '') ?? 0;
    final couponRaw = json['couponCode']?.toString().trim();
    final receiptUrl = json['paymentReceiptUrl']?.toString().trim() ?? '';
    final hasReceiptAttachment = attachmentList.any((a) {
      final kindName = (a['kind'] ?? '').toString();
      final url = (a['fileUrl'] ?? a['url'] ?? a['path'])?.toString() ?? '';
      return kindName == 'receipt' && url.isNotEmpty;
    });

    final courseIdRaw = json['courseId'] ?? courseMap?['_id'] ?? courseMap?['id'];
    final courseId = _mongoId(courseIdRaw);

    return OrderModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      kind: kind,
      status: _mapStatus(
        statusRaw,
        hasPendingEdit: hasPendingEdit,
        kind: kind,
      ),
      titleKey: title,
      // Keep empty for courses so AppRemoteImage can pick a themed local fallback.
      imageAsset: image.isEmpty
          ? (kind == OrderKind.course
              ? ''
              : AssetsManager.serviceUniversityProjects)
          : image,
      date: _formatDate(json['createdAt']?.toString()),
      courseId: courseId.isEmpty ? null : courseId,
      totalPrice: price == null ? null : _formatPrice(price),
      descriptionKey: description,
      descriptionSectionKey:
          kind == OrderKind.service ? 'service_form_thesis_title_label' : null,
      attachment: reference,
      deliveryAttachment: deliverable,
      infoNoteKey: statusRaw == 'pending_review'
          ? 'orders_receipt_review_note'
          : null,
      freeEditsRemaining: freeEditsRemaining?.toInt(),
      detailsCtaKey: kind == OrderKind.course
          ? 'orders_cta_course_details'
          : 'orders_cta_request_details',
      discountAmount: discountAmount,
      couponCode: (couponRaw == null || couponRaw.isEmpty) ? null : couponRaw,
      hasPaymentReceipt: receiptUrl.isNotEmpty || hasReceiptAttachment,
    );
  }

  static OrderStatus _mapStatus(
    String status, {
    required bool hasPendingEdit,
    required OrderKind kind,
  }) {
    if (hasPendingEdit) return OrderStatus.editing;
    if (kind == OrderKind.course) {
      return switch (status) {
        'approved' || 'paid' || 'completed' || 'active' =>
          OrderStatus.approved,
        'rejected' || 'quote_rejected' || 'cancelled' || 'canceled' =>
          OrderStatus.rejected,
        'pending_review' => OrderStatus.underReview,
        _ => OrderStatus.underReview,
      };
    }
    return switch (status) {
      'approved' => OrderStatus.approved,
      'pending_review' => OrderStatus.underReview,
      'rejected' || 'quote_rejected' || 'cancelled' || 'canceled' =>
        OrderStatus.rejected,
      'quote_available' => OrderStatus.priceOffer,
      'waiting_for_quote' => OrderStatus.waitingQuote,
      'delivered' => OrderStatus.delivered,
      'in_progress' => OrderStatus.inProgress,
      _ => OrderStatus.underReview,
    };
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/${m}/${dt.year}';
  }

  static String _formatPrice(dynamic value) {
    if (value is num) return value.toStringAsFixed(2);
    return value.toString();
  }

  static String _mongoId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is Map) {
      return _mongoId(
        value[r'$oid'] ?? value['_id'] ?? value['id'] ?? value['oid'],
      );
    }
    return value.toString().trim();
  }

  static String _sizeLabel(dynamic kb) {
    if (kb is num) {
      if (kb >= 1024) return '${(kb / 1024).toStringAsFixed(1)} MB';
      return '${kb.toStringAsFixed(0)} KB';
    }
    return '';
  }
}
