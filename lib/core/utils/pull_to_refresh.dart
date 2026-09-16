import 'package:flutter/foundation.dart';

Future<void> runPullToRefresh({
  required String screen,
  required bool Function() isBusy,
  required void Function(bool busy) setBusy,
  required Future<bool> Function() action,
}) async {
  if (isBusy()) return;
  setBusy(true);
  debugPrint('[PullToRefresh][$screen] started');
  try {
    final ok = await action();
    if (ok) {
      debugPrint('[PullToRefresh][$screen] success');
    }
  } catch (e) {
    debugPrint('[PullToRefresh][$screen] failed: $e');
  } finally {
    setBusy(false);
  }
}
