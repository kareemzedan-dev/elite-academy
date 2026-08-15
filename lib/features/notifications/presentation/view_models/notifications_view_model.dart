import 'package:flutter/material.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_category.dart';
import 'package:elite_academy/features/notifications/domain/entities/notification_item.dart';

class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel() {
    _items = List<NotificationItem>.from(_demoItems);
  }

  NotificationCategory _selected = NotificationCategory.all;
  List<NotificationItem> _items = [];

  NotificationCategory get selectedCategory => _selected;

  List<NotificationItem> get filteredItems {
    if (_selected == NotificationCategory.all) return _items;
    return _items.where((e) => e.category == _selected).toList();
  }

  bool get isEmpty => filteredItems.isEmpty;

  void selectCategory(NotificationCategory category) {
    if (_selected == category) return;
    _selected = category;
    notifyListeners();
  }

  void clearForEmptyDemo() {
    _items = [];
    notifyListeners();
  }

  static const List<NotificationItem> _demoItems = [
    NotificationItem(
      id: '1',
      titleKey: 'notifications_item_1_title',
      bodyKey: 'notifications_item_1_body',
      timeLabel: '11/06/2026 - 14:21',
      category: NotificationCategory.orders,
      isUnread: true,
    ),
    NotificationItem(
      id: '2',
      titleKey: 'notifications_item_2_title',
      bodyKey: 'notifications_item_2_body',
      timeLabel: '11/06/2026 - 14:21',
      category: NotificationCategory.offers,
      isUnread: true,
    ),
    NotificationItem(
      id: '3',
      titleKey: 'notifications_item_3_title',
      bodyKey: 'notifications_item_3_body',
      timeLabel: '11/06/2026 - 14:21',
      category: NotificationCategory.wallet,
      isUnread: false,
    ),
    NotificationItem(
      id: '4',
      titleKey: 'notifications_item_4_title',
      bodyKey: 'notifications_item_4_body',
      timeLabel: '11/06/2026 - 14:21',
      category: NotificationCategory.orders,
      isUnread: true,
    ),
    NotificationItem(
      id: '5',
      titleKey: 'notifications_item_5_title',
      bodyKey: 'notifications_item_5_body',
      timeLabel: '11/06/2026 - 14:21',
      category: NotificationCategory.offers,
      isUnread: false,
    ),
  ];
}
