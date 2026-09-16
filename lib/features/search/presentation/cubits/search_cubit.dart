import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/entities/course_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/course_card_data.dart';

enum SearchStatus { initial, loading, ready, error }

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.status = SearchStatus.initial,
    this.allCourses = const [],
    this.failure,
  });

  final String query;
  final SearchStatus status;
  final List<CourseCardData> allCourses;
  final Failure? failure;

  bool get hasQuery => query.trim().isNotEmpty;

  List<String> get suggestions {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return allCourses
        .map((c) => c.titleKey)
        .where((title) => title.toLowerCase().contains(q))
        .take(8)
        .toList();
  }

  SearchState copyWith({
    String? query,
    SearchStatus? status,
    List<CourseCardData>? allCourses,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      status: status ?? this.status,
      allCourses: allCourses ?? this.allCourses,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [query, status, allCourses, failure];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required GetCoursesUseCase getCoursesUseCase,
    String initialQuery = '',
  })  : _getCoursesUseCase = getCoursesUseCase,
        super(SearchState(query: initialQuery)) {
    controller = TextEditingController(text: initialQuery);
    controller.addListener(_onTextChanged);
    load();
  }

  final GetCoursesUseCase _getCoursesUseCase;
  late final TextEditingController controller;
  bool _refreshing = false;

  Future<void> load() async {
    emit(state.copyWith(status: SearchStatus.loading, clearFailure: true));
    await _fetchCourses(silent: false);
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Search',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () => _fetchCourses(silent: true),
    );
  }

  Future<bool> _fetchCourses({required bool silent}) async {
    final result = await _getCoursesUseCase(section: 'all');
    return result.fold(
      onFailure: (failure) {
        if (silent) {
          debugPrint('[PullToRefresh][Search] failed: $failure');
          return false;
        }
        emit(
          state.copyWith(
            status: SearchStatus.error,
            failure: failure,
            allCourses: const [],
          ),
        );
        return false;
      },
      onSuccess: (items) {
        emit(
          state.copyWith(
            status: SearchStatus.ready,
            allCourses: items.map(_mapCourse).toList(),
            clearFailure: true,
          ),
        );
        return true;
      },
    );
  }

  CourseCardData _mapCourse(CourseEntity entity) {
    return CourseCardData(
      id: entity.id,
      titleKey: entity.title,
      imageAsset: entity.thumbnailUrl?.trim() ?? '',
      rating: entity.ratingAvg,
      reviews: entity.ratingCount.toDouble(),
      price: entity.price.toStringAsFixed(2),
      isBestSeller: entity.isFeatured,
      categoryId: entity.categoryId,
    );
  }

  void _onTextChanged() {
    final next = controller.text;
    if (next == state.query) return;
    emit(state.copyWith(query: next));
  }

  void clear() {
    controller.clear();
  }

  void applySuggestion(String suggestionText) {
    controller.text = suggestionText;
    controller.selection = TextSelection.collapsed(
      offset: suggestionText.length,
    );
  }

  @override
  Future<void> close() {
    controller.removeListener(_onTextChanged);
    controller.dispose();
    return super.close();
  }
}
