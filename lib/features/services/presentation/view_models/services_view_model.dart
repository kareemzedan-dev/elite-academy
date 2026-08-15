import 'package:flutter/foundation.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/services_demo_data.dart';

class ServicesViewModel extends ChangeNotifier {
  int get supportBadge => 1;
  int get notificationBadge => 3;

  List<ServiceItem> get services => ServicesDemoData.items;
}
