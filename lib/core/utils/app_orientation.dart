import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Phones stay portrait. Tablets (shortest side >= 600) may rotate.
class AppOrientation {
  AppOrientation._();

  static const double tabletShortestSide = 600;

  static const List<DeviceOrientation> phone = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ];

  static const List<DeviceOrientation> tablet = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  static bool isTabletSize(Size size) =>
      size.shortestSide >= tabletShortestSide;

  static Size sizeFromPlatformView() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    return view.physicalSize / view.devicePixelRatio;
  }

  static List<DeviceOrientation> preferredForSize(Size size) =>
      isTabletSize(size) ? tablet : phone;

  static Future<void> applyForSize(Size size) {
    return SystemChrome.setPreferredOrientations(preferredForSize(size));
  }

  static Future<void> applyFromPlatformView() {
    return applyForSize(sizeFromPlatformView());
  }
}
