import 'package:elite_academy/core/utils/assets_manager.dart';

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
}

class OrderAttachment {
  const OrderAttachment({
    required this.name,
    required this.sizeLabel,
  });

  final String name;
  final String sizeLabel;
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.kind,
    required this.status,
    required this.titleKey,
    required this.imageAsset,
    required this.date,
    this.totalPrice,
    this.descriptionKey,
    this.descriptionSectionKey,
    this.attachment,
    this.deliveryAttachment,
    this.infoNoteKey,
    this.freeEditsRemaining,
    this.detailsCtaKey,
  });

  final String id;
  final OrderKind kind;
  final OrderStatus status;
  final String titleKey;
  final String imageAsset;
  final String date;
  final String? totalPrice;
  final String? descriptionKey;
  final String? descriptionSectionKey;
  final OrderAttachment? attachment;
  final OrderAttachment? deliveryAttachment;
  final String? infoNoteKey;
  final int? freeEditsRemaining;
  final String? detailsCtaKey;

  bool get isCourse => kind == OrderKind.course;
  bool get hasPriceOffer => status == OrderStatus.priceOffer;
}

class OrdersDemoData {
  OrdersDemoData._();

  static const List<OrderItem> items = [
    OrderItem(
      id: 'c1',
      kind: OrderKind.course,
      status: OrderStatus.approved,
      titleKey: 'learning_course_calculus',
      imageAsset: AssetsManager.courseThumbnail,
      date: '10/08/2026',
      detailsCtaKey: 'orders_cta_course_details',
    ),
    OrderItem(
      id: 's1',
      kind: OrderKind.service,
      status: OrderStatus.underReview,
      titleKey: 'service_thesis_title',
      imageAsset: AssetsManager.serviceThesisProofreading,
      date: '10/08/2026',
      descriptionKey: 'orders_demo_thesis_description',
      descriptionSectionKey: 'service_form_thesis_title_label',
      attachment: OrderAttachment(
        name: 'الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      infoNoteKey: 'orders_receipt_review_note',
      detailsCtaKey: 'orders_cta_request_details',
    ),
    OrderItem(
      id: 's2',
      kind: OrderKind.service,
      status: OrderStatus.priceOffer,
      titleKey: 'service_powerpoint_title_short',
      imageAsset: AssetsManager.servicePowerpoint,
      date: '10/08/2026',
      totalPrice: '25.00',
      descriptionKey: 'orders_demo_presentation_description',
      descriptionSectionKey: 'service_form_presentation_label',
      attachment: OrderAttachment(
        name: 'محتوى-مشروع-التحول-الرقمي.docx',
        sizeLabel: '2.4 MB',
      ),
      detailsCtaKey: 'orders_cta_request_details',
    ),
    OrderItem(
      id: 's3',
      kind: OrderKind.service,
      status: OrderStatus.waitingQuote,
      titleKey: 'service_powerpoint_title_short',
      imageAsset: AssetsManager.servicePowerpoint,
      date: '10/08/2026',
      descriptionKey: 'orders_demo_presentation_description',
      descriptionSectionKey: 'service_form_presentation_label',
      attachment: OrderAttachment(
        name: 'محتوى-مشروع-التحول-الرقمي.docx',
        sizeLabel: '2.4 MB',
      ),
      detailsCtaKey: 'orders_cta_request_details',
    ),
    OrderItem(
      id: 's4',
      kind: OrderKind.service,
      status: OrderStatus.delivered,
      titleKey: 'service_university_projects_title',
      imageAsset: AssetsManager.serviceUniversityProjects,
      date: '10/08/2026',
      descriptionKey: 'orders_demo_thesis_description',
      descriptionSectionKey: 'service_form_thesis_title_label',
      attachment: OrderAttachment(
        name: 'الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      deliveryAttachment: OrderAttachment(
        name: 'تسليم_الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      freeEditsRemaining: 5,
      detailsCtaKey: 'orders_cta_request_details',
    ),
    OrderItem(
      id: 's5',
      kind: OrderKind.service,
      status: OrderStatus.inProgress,
      titleKey: 'service_thesis_title',
      imageAsset: AssetsManager.serviceThesisProofreading,
      date: '10/08/2026',
      descriptionKey: 'orders_demo_thesis_description',
      descriptionSectionKey: 'service_form_thesis_title_label',
      attachment: OrderAttachment(
        name: 'الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      detailsCtaKey: 'orders_cta_request_details',
    ),
    OrderItem(
      id: 's6',
      kind: OrderKind.service,
      status: OrderStatus.editing,
      titleKey: 'service_thesis_title',
      imageAsset: AssetsManager.serviceThesisProofreading,
      date: '10/08/2026',
      descriptionKey: 'orders_demo_thesis_description',
      descriptionSectionKey: 'service_form_thesis_title_label',
      attachment: OrderAttachment(
        name: 'الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      deliveryAttachment: OrderAttachment(
        name: 'تسليم_الرسالة_الجامعية.docx',
        sizeLabel: '2.4 MB',
      ),
      freeEditsRemaining: 5,
      detailsCtaKey: 'orders_cta_request_details',
    ),
  ];
}
