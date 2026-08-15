import 'package:flutter/material.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel({this.onFinished});

  final VoidCallback? onFinished;

  double _progress = 0;

  double get progress => _progress;

  int get progressPercent => (_progress * 100).clamp(0, 100).round();

  void updateProgress(double value) {
    final next = value.clamp(0.0, 1.0);
    if ((next - _progress).abs() < 0.001) return;
    _progress = next;
    notifyListeners();
  }

  void complete() {
    _progress = 1;
    notifyListeners();
    onFinished?.call();
  }
}
