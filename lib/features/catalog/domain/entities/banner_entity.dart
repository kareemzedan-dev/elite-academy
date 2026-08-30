import 'package:elite_academy/features/catalog/domain/entities/banner_navigation_target.dart';
import 'package:elite_academy/features/catalog/domain/entities/coupon_entity.dart';

class BannerEntity {
  const BannerEntity({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.order,
    required this.isActive,
    this.coupon,
  });

  final String id;
  final String title;
  final String imageUrl;
  final int order;
  final bool isActive;
  final CouponEntity? coupon;

  /// Source of truth: `coupon.targetType` + `coupon.targetId`.
  /// Null when inactive, missing coupon, or missing/unsupported target.
  BannerNavigationTarget? get navigationTarget {
    if (!isActive) return null;
    final coupon = this.coupon;
    if (coupon == null) return null;

    final targetId = coupon.targetId?.trim() ?? '';
    if (targetId.isEmpty) return null;

    switch (coupon.targetType.trim().toLowerCase()) {
      case 'course':
        return BannerNavigationTarget(
          type: BannerTargetType.course,
          targetId: targetId,
        );
      case 'service':
        return BannerNavigationTarget(
          type: BannerTargetType.service,
          targetId: targetId,
        );
      default:
        return null;
    }
  }
}
