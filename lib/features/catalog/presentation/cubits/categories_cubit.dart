import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/pull_to_refresh.dart';
import 'package:elite_academy/features/catalog/domain/category_icon_resolver.dart';
import 'package:elite_academy/features/catalog/domain/entities/category_entity.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';

enum CategoriesStatus { loading, loaded, empty, error }

class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = CategoriesStatus.loading,
    this.categories = const [],
    this.failure,
  });

  final CategoriesStatus status;
  final List<CategoryItem> categories;
  final Failure? failure;

  @override
  List<Object?> get props => [status, categories, failure];
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({required GetCategoriesUseCase getCategoriesUseCase})
      : _getCategoriesUseCase = getCategoriesUseCase,
        super(const CategoriesState()) {
    load();
  }

  final GetCategoriesUseCase _getCategoriesUseCase;
  bool _refreshing = false;

  static const _accentPalette = <Color>[
    Color(0xFF7A5C9E),
    Color(0xFFD8667A),
    Color(0xFF328078),
    Color(0xFFD08A32),
    Color(0xFF5B8DEF),
    Color(0xFF4CAF7A),
  ];

  Future<void> load() async {
    emit(const CategoriesState(status: CategoriesStatus.loading));

    final result = await _getCategoriesUseCase();
    result.fold(
      onFailure: (failure) {
        emit(CategoriesState(status: CategoriesStatus.error, failure: failure));
      },
      onSuccess: (items) {
        if (items.isEmpty) {
          emit(const CategoriesState(status: CategoriesStatus.empty));
        } else {
          emit(
            CategoriesState(
              status: CategoriesStatus.loaded,
              categories: items.map(_mapCategory).toList(),
            ),
          );
        }
      },
    );
  }

  Future<void> refresh() {
    return runPullToRefresh(
      screen: 'Categories',
      isBusy: () => _refreshing,
      setBusy: (busy) => _refreshing = busy,
      action: () async {
        final result = await _getCategoriesUseCase();
        return result.fold(
          onFailure: (failure) {
            debugPrint('[PullToRefresh][Categories] failed: $failure');
            return false;
          },
          onSuccess: (items) {
            if (isClosed) return false;
            if (items.isEmpty) {
              emit(const CategoriesState(status: CategoriesStatus.empty));
            } else {
              emit(
                CategoriesState(
                  status: CategoriesStatus.loaded,
                  categories: items.map(_mapCategory).toList(),
                ),
              );
            }
            return true;
          },
        );
      },
    );
  }

  CategoryItem _mapCategory(CategoryEntity entity) {
    final index = entity.order % _accentPalette.length;
    debugPrint(
      '[CategoryIconDebug] CategoriesCubit entity '
      'id=${entity.id} icon=${entity.icon} iconType=${entity.iconType}',
    );

    final resolved = CategoryIconResolver.resolve(
      categoryId: entity.id,
      rawIcon: entity.icon,
      iconType: entity.iconType,
    );

    final item = CategoryItem(
      id: entity.id,
      name: entity.arabicName,
      nameEn: entity.nameEn,
      courseCount: entity.courseCount,
      accentColor: _accentPalette[index],
      iconUrl: resolved.iconUrl,
      iconData: resolved.iconData,
    );

    debugPrint(
      '[CategoryIconDebug] CategoriesCubit CategoryItem '
      'id=${item.id} iconUrl=${item.iconUrl} iconData=${item.iconData}',
    );
    return item;
  }
}
