import 'package:elite_academy/features/catalog/data/models/coupon_model.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';

class BannerModel extends BannerEntity {
  const BannerModel({
    required super.id,
    required super.title,
    required super.imageUrl,
    required super.order,
    required super.isActive,
    super.coupon,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      order: _asInt(json['order']),
      isActive: json['isActive'] == true,
      coupon: _parseCoupon(json['couponId'] ?? json['coupon']),
    );
  }

  /// [couponId] may be a populated Coupon map or a plain id string.
  static CouponModel? _parseCoupon(dynamic raw) {
    if (raw is Map) {
      return CouponModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
