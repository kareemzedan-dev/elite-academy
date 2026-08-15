enum NotificationCategory {
  all,
  orders,
  offers,
  wallet,
}

extension NotificationCategoryX on NotificationCategory {
  String get labelKey {
    switch (this) {
      case NotificationCategory.all:
        return 'notifications_filter_all';
      case NotificationCategory.orders:
        return 'notifications_filter_orders';
      case NotificationCategory.offers:
        return 'notifications_filter_offers';
      case NotificationCategory.wallet:
        return 'notifications_filter_wallet';
    }
  }
}
