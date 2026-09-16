import 'package:flutter/material.dart';

/// Lets nested tabs (e.g. Home) switch the main bottom-nav index.
class ShellTabNavigator extends InheritedWidget {
  const ShellTabNavigator({
    super.key,
    required this.goToTab,
    required super.child,
  });

  final ValueChanged<int> goToTab;

  static const int home = 0;
  static const int learning = 1;
  static const int services = 2;
  static const int orders = 3;
  static const int profile = 4;

  static ShellTabNavigator? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellTabNavigator>();
  }

  static void go(BuildContext context, int index) {
    maybeOf(context)?.goToTab(index);
  }

  @override
  bool updateShouldNotify(ShellTabNavigator oldWidget) {
    return goToTab != oldWidget.goToTab;
  }
}
