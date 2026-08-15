import 'package:elite_academy/core/utils/assets_manager.dart';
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

class OrderSummaryData {
  const OrderSummaryData({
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
  });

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

  static const PaymentInfo demoPayment = PaymentInfo(
    bankNameKey: 'order_summary_bank_value',
    iban: 'JO00 ARAB 0000 0000',
    beneficiaryKey: 'order_summary_beneficiary_value',
  );

  factory OrderSummaryData.fromCourse(CourseDetailsData course) {
    return OrderSummaryData(
      titleKey: course.titleKey,
      imageAsset: course.imageAsset,
      price: course.price,
      rating: course.reviewsScore,
      maxRating: 5.0,
      lecturesCount: 24,
      hoursCount: 8,
      payment: demoPayment,
    );
  }

  factory OrderSummaryData.fromService(ServiceItem service) {
    return OrderSummaryData(
      titleKey: service.titleKey,
      imageAsset: service.imageAsset,
      price: service.startingPrice ?? service.listPrice ?? '0.00',
      rating: 0,
      maxRating: 5.0,
      lecturesCount: 0,
      hoursCount: 0,
      payment: demoPayment,
      isService: true,
      priceLabelKey: 'order_summary_service_price',
    );
  }

  static const OrderSummaryData demo = OrderSummaryData(
    titleKey: 'course_details_title_digital',
    imageAsset: AssetsManager.courseThumbnail,
    price: '49.00',
    rating: 4.8,
    maxRating: 5.0,
    lecturesCount: 24,
    hoursCount: 8,
    payment: demoPayment,
  );
}
