/// Destination resolved from a banner's populated coupon.
enum BannerTargetType { course, service, coursesListing }

class BannerNavigationTarget {
  const BannerNavigationTarget({
    required this.type,
    required this.targetId,
  });

  final BannerTargetType type;
  final String targetId;
}
