enum OrdersFilter { all, courses, services }

extension OrdersFilterX on OrdersFilter {
  String get labelKey => switch (this) {
        OrdersFilter.all => 'orders_filter_all',
        OrdersFilter.courses => 'orders_filter_courses',
        OrdersFilter.services => 'orders_filter_services',
      };
}

enum OrderKind { course, service }

enum OrderStatus {
  /// Course approved / certified.
  approved,

  /// Payment or request under admin review.
  underReview,

  /// Custom quote available to accept/reject.
  priceOffer,

  /// Waiting for team to send a quote.
  waitingQuote,

  /// Service delivered; free edits available.
  delivered,

  /// Work in progress / preparing.
  inProgress,

  /// Free edit currently in progress.
  editing,

  /// Quote or request was rejected.
  rejected,
}

class OrderAttachment {
  const OrderAttachment({
    required this.name,
    required this.sizeLabel,
    this.url,
  });

  final String name;
  final String sizeLabel;

  /// Absolute or API-relative file URL from `fileUrl`.
  final String? url;
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.kind,
    required this.status,
    required this.titleKey,
    required this.imageAsset,
    required this.date,
    this.courseId,
    this.totalPrice,
    this.descriptionKey,
    this.descriptionSectionKey,
    this.attachment,
    this.deliveryAttachment,
    this.infoNoteKey,
    this.freeEditsRemaining,
    this.detailsCtaKey,
    this.discountAmount = 0,
    this.couponCode,
    this.hasPaymentReceipt = false,
  });

  final String id;
  final OrderKind kind;
  final OrderStatus status;
  final String titleKey;
  final String imageAsset;
  final String date;

  /// Populated course `_id` for course orders — used to resolve enrollment.
  final String? courseId;
  final String? totalPrice;
  final String? descriptionKey;
  final String? descriptionSectionKey;
  final OrderAttachment? attachment;
  final OrderAttachment? deliveryAttachment;
  final String? infoNoteKey;
  final int? freeEditsRemaining;
  final String? detailsCtaKey;
  final double discountAmount;
  final String? couponCode;
  final bool hasPaymentReceipt;

  bool get isCourse => kind == OrderKind.course;
  bool get hasPriceOffer => status == OrderStatus.priceOffer;
  bool get canUploadPaymentReceipt =>
      status == OrderStatus.underReview && !hasPaymentReceipt;

  OrderItem copyWith({OrderStatus? status, bool? hasPaymentReceipt}) {
    return OrderItem(
      id: id,
      kind: kind,
      status: status ?? this.status,
      titleKey: titleKey,
      imageAsset: imageAsset,
      date: date,
      courseId: courseId,
      totalPrice: totalPrice,
      descriptionKey: descriptionKey,
      descriptionSectionKey: descriptionSectionKey,
      attachment: attachment,
      deliveryAttachment: deliveryAttachment,
      infoNoteKey: infoNoteKey,
      freeEditsRemaining: freeEditsRemaining,
      detailsCtaKey: detailsCtaKey,
      discountAmount: discountAmount,
      couponCode: couponCode,
      hasPaymentReceipt: hasPaymentReceipt ?? this.hasPaymentReceipt,
    );
  }
}
