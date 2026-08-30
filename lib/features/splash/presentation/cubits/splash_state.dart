import 'package:equatable/equatable.dart';

class SplashState extends Equatable {
  const SplashState({this.progress = 0});

  final double progress;

  int get progressPercent => (progress * 100).clamp(0, 100).round();

  SplashState copyWith({double? progress}) {
    return SplashState(progress: progress ?? this.progress);
  }

  @override
  List<Object?> get props => [progress];
}
