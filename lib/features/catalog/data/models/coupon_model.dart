import 'package:elite_academy/features/catalog/domain/entities/coupon_entity.dart';

class CouponModel extends CouponEntity {
  const CouponModel({
    required super.id,
    required super.code,
    required super.discountType,
    required super.discountValue,
    super.maxDiscountAmount,
    required super.targetType,
    super.targetId,
    super.minOrderValue,
    super.maxUsesPerUser,
    super.maxUsesTotal,
    super.usedCount,
    required super.startDate,
    required super.endDate,
    required super.isActive,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      discountType: (json['discountType'] ?? '').toString(),
      discountValue: _asNum(json['discountValue']) ?? 0,
      maxDiscountAmount: _asNum(json['maxDiscountAmount']),
      targetType: (json['targetType'] ?? '').toString(),
      targetId: _parseTargetId(json['targetId']),
      minOrderValue: _asNum(json['minOrderValue']),
      maxUsesPerUser: _asIntOrNull(json['maxUsesPerUser']),
      maxUsesTotal: _asIntOrNull(json['maxUsesTotal']),
      usedCount: _asIntOrNull(json['usedCount']),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? '').toString(),
      isActive: json['isActive'] != false,
    );
  }

  /// Accepts a plain id string or a nested `{ _id }` object.
  static String? _parseTargetId(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map) {
      final id = raw['_id'] ?? raw['id'];
      final value = id?.toString().trim() ?? '';
      return value.isEmpty ? null : value;
    }
    final value = raw.toString().trim();
    return value.isEmpty ? null : value;
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static int? _asIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
