import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CourseRatingState extends Equatable {
  const CourseRatingState({
    this.rating = 0,
    this.comment = '',
  });

  final double rating;
  final String comment;

  bool get canSubmit => rating >= 1;

  CourseRatingState copyWith({
    double? rating,
    String? comment,
  }) {
    return CourseRatingState(
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
    );
  }

  @override
  List<Object?> get props => [rating, comment];
}

class CourseRatingCubit extends Cubit<CourseRatingState> {
  CourseRatingCubit({double initialRating = 0})
      : super(CourseRatingState(rating: initialRating));

  void setRating(double value) {
    if (state.rating == value) return;
    emit(state.copyWith(rating: value));
  }

  void setComment(String value) {
    emit(state.copyWith(comment: value));
  }
}
