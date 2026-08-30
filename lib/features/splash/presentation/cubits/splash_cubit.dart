import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/features/splash/presentation/cubits/splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({this.onFinished}) : super(const SplashState());

  final VoidCallback? onFinished;

  void updateProgress(double value) {
    final next = value.clamp(0.0, 1.0);
    if ((next - state.progress).abs() < 0.001) return;
    emit(state.copyWith(progress: next));
  }

  void complete() {
    emit(state.copyWith(progress: 1));
    onFinished?.call();
  }
}
