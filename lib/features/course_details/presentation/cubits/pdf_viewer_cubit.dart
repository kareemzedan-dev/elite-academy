import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

class PdfViewerState extends Equatable {
  const PdfViewerState({
    required this.fileNameKey,
    this.pages = defaultPages,
    this.totalPages = 23,
    this.currentPage = 0,
    this.zoom = 1.0,
    this.isFullscreen = false,
  });

  final String fileNameKey;
  final List<String> pages;
  final int totalPages;
  final int currentPage;
  final double zoom;
  final bool isFullscreen;

  int get pageNumber => currentPage + 1;
  int get zoomPercent => (zoom * 100).round();
  String get currentPageAsset => pages[currentPage % pages.length];

  String pageAssetAt(int index) => pages[index % pages.length];

  static const List<String> defaultPages = [
    AssetsManager.pdfPage1,
    AssetsManager.pdfPage2,
    AssetsManager.pdfPage3,
    AssetsManager.pdfPage4,
  ];

  PdfViewerState copyWith({
    int? currentPage,
    double? zoom,
    bool? isFullscreen,
  }) {
    return PdfViewerState(
      fileNameKey: fileNameKey,
      pages: pages,
      totalPages: totalPages,
      currentPage: currentPage ?? this.currentPage,
      zoom: zoom ?? this.zoom,
      isFullscreen: isFullscreen ?? this.isFullscreen,
    );
  }

  @override
  List<Object?> get props =>
      [fileNameKey, pages, totalPages, currentPage, zoom, isFullscreen];
}

class PdfViewerCubit extends Cubit<PdfViewerState> {
  PdfViewerCubit({
    required String fileNameKey,
    int totalPages = 23,
    List<String>? pageAssets,
  }) : super(
          PdfViewerState(
            fileNameKey: fileNameKey,
            totalPages: totalPages,
            pages: pageAssets ?? PdfViewerState.defaultPages,
          ),
        );

  void selectPage(int index) {
    if (index < 0 || index >= state.totalPages) return;
    if (state.currentPage == index) return;
    emit(state.copyWith(currentPage: index));
  }

  void zoomIn() {
    emit(state.copyWith(zoom: (state.zoom + 0.1).clamp(0.5, 2.0)));
  }

  void zoomOut() {
    emit(state.copyWith(zoom: (state.zoom - 0.1).clamp(0.5, 2.0)));
  }

  void toggleFullscreen() {
    emit(state.copyWith(isFullscreen: !state.isFullscreen));
  }
}
