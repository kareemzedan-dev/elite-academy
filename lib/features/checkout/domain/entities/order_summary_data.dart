import 'package:elite_academy/features/course_details/domain/entities/course_details_data.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';

enum PaymentMethod { bank, zainCash, cliq }

class PaymentInfo {
  const PaymentInfo({
    required this.bankNameKey,
    required this.iban,
    required this.beneficiaryKey,
  });

  final String bankNameKey;
  final String iban;
  final String beneficiaryKey;
}

/// Local checkout draft — no backend order exists until final submit.
class OrderSummaryData {
  OrderSummaryData({
    required this.titleKey,
    required this.imageAsset,
    required this.price,
    required this.rating,
    required this.maxRating,
    required this.lecturesCount,
    required this.hoursCount,
    required this.payment,
    this.isService = false,
    this.priceLabelKey = 'order_summary_course_price',
    this.orderId,
    this.courseId,
    this.serviceId,
    this.requestFields,
    String? originalPrice,
    this.couponCode,
    this.discountAmount,
  }) : originalPrice = originalPrice ?? price;

  final String titleKey;
  final String imageAsset;
  final String price;
  final double rating;
  final double maxRating;
  final int lecturesCount;
  final int hoursCount;
  final PaymentInfo payment;
  final bool isService;
  final String priceLabelKey;

  /// Only set after a successful final create (should stay null on summary).
  final String? orderId;
  final String? courseId;
  final String? serviceId;

  /// Service request form answers kept locally until final create.
  final Map<String, dynamic>? requestFields;

  final String originalPrice;
  final String? couponCode;
  final double? discountAmount;

  String get orderType => isService ? 'service' : 'course';

  OrderSummaryData copyWith({
    String? titleKey,
    String? imageAsset,
    String? price,
    double? rating,
    double? maxRating,
    int? lecturesCount,
    int? hoursCount,
    PaymentInfo? payment,
    bool? isService,
    String? priceLabelKey,
    String? orderId,
    String? courseId,
    String? serviceId,
    Map<String, dynamic>? requestFields,
    String? originalPrice,
    String? couponCode,
    double? discountAmount,
    bool clearCouponCode = false,
    bool clearDiscountAmount = false,
    bool clearOrderId = false,
    bool clearRequestFields = false,
  }) {
    return OrderSummaryData(
      titleKey: titleKey ?? this.titleKey,
      imageAsset: imageAsset ?? this.imageAsset,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      maxRating: maxRating ?? this.maxRating,
      lecturesCount: lecturesCount ?? this.lecturesCount,
      hoursCount: hoursCount ?? this.hoursCount,
      payment: payment ?? this.payment,
      isService: isService ?? this.isService,
      priceLabelKey: priceLabelKey ?? this.priceLabelKey,
      orderId: clearOrderId ? null : (orderId ?? this.orderId),
      courseId: courseId ?? this.courseId,
      serviceId: serviceId ?? this.serviceId,
      requestFields: clearRequestFields
          ? null
          : (requestFields ?? this.requestFields),
      originalPrice: originalPrice ?? this.originalPrice,
      couponCode: clearCouponCode ? null : (couponCode ?? this.couponCode),
      discountAmount: clearDiscountAmount
          ? null
          : (discountAmount ?? this.discountAmount),
    );
  }

  OrderSummaryData copyWithPayment(PaymentInfo payment) {
    return copyWith(payment: payment);
  }

  /// Placeholder until [GetPaymentSettingsUseCase] fills real bank details.
  static const PaymentInfo pendingPayment = PaymentInfo(
    bankNameKey: '',
    iban: '',
    beneficiaryKey: '',
  );

  factory OrderSummaryData.fromCourse(
    CourseDetailsData course, {
    String? courseId,
  }) {
    final lecturesFromSections = course.sections.fold<int>(
      0,
      (sum, section) => sum + section.lessonsCount,
    );

    return OrderSummaryData(
      titleKey: course.titleKey,
      imageAsset: course.imageAsset,
      price: course.price,
      originalPrice: course.price,
      rating: course.reviewsScore,
      maxRating: 5.0,
      lecturesCount: lecturesFromSections,
      hoursCount: 0,
      payment: pendingPayment,
      courseId: courseId,
    );
  }

  factory OrderSummaryData.fromService(
    ServiceItem service, {
    String? orderId,
    Map<String, dynamic>? requestFields,
  }) {
    final price = service.startingPrice ?? service.listPrice ?? '0.00';
    return OrderSummaryData(
      titleKey: service.titleKey,
      imageAsset: service.imageAsset,
      price: price,
      originalPrice: price,
      rating: 0,
      maxRating: 5.0,
      lecturesCount: 0,
      hoursCount: 0,
      payment: pendingPayment,
      isService: true,
      priceLabelKey: 'order_summary_service_price',
      orderId: orderId,
      serviceId: service.id,
      requestFields: requestFields,
    );
  }
}
