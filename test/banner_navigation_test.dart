import 'package:flutter_test/flutter_test.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_entity.dart';
import 'package:elite_academy/features/catalog/domain/entities/banner_navigation_target.dart';
import 'package:elite_academy/features/catalog/domain/entities/coupon_entity.dart';

void main() {
  CouponEntity coupon({
    required String targetType,
    String? targetId,
  }) {
    return CouponEntity(
      id: 'c1',
      code: 'SUMMER20',
      discountType: 'percent',
      discountValue: 20,
      targetType: targetType,
      targetId: targetId,
      startDate: '',
      endDate: '',
      isActive: true,
    );
  }

  test('all_courses with no targetId navigates to courses listing', () {
    const banner = BannerEntity(
      id: 'b1',
      title: 'Summer',
      imageUrl: 'https://cdn.example/x.png',
      order: 1,
      isActive: true,
      coupon: CouponEntity(
        id: 'c1',
        code: 'SUMMER20',
        discountType: 'percent',
        discountValue: 20,
        targetType: 'all_courses',
        startDate: '',
        endDate: '',
        isActive: true,
      ),
    );

    expect(banner.navigationTarget?.type, BannerTargetType.coursesListing);
    expect(banner.navigationTarget?.targetId, '');
  });

  test('course target without id does not invent a destination', () {
    final banner = BannerEntity(
      id: 'b1',
      title: 'Course',
      imageUrl: '',
      order: 0,
      isActive: true,
      coupon: coupon(targetType: 'course', targetId: null),
    );
    expect(banner.navigationTarget, isNull);
  });
}
