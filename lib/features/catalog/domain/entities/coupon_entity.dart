class CouponEntity {
  const CouponEntity({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.targetType,
    this.targetId,
    this.minOrderValue,
    this.maxUsesPerUser,
    this.maxUsesTotal,
    this.usedCount,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  final String id;
  final String code;
  final String discountType;
  final num discountValue;
  final num? maxDiscountAmount;
  final String targetType;
  final String? targetId;
  final num? minOrderValue;
  final int? maxUsesPerUser;
  final int? maxUsesTotal;
  final int? usedCount;
  final String startDate;
  final String endDate;
  final bool isActive;
}
