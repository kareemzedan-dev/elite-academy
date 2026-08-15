import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

class PdfViewerViewModel extends ChangeNotifier {
  PdfViewerViewModel({
    required this.fileNameKey,
    this.totalPages = 23,
    List<String>? pageAssets,
  }) : pages = pageAssets ?? _defaultPages;

  final String fileNameKey;
  final List<String> pages;
  final int totalPages;

  int _currentPage = 0;
  double _zoom = 1.0;
  bool _isFullscreen = false;

  int get currentPage => _currentPage;
  int get pageNumber => _currentPage + 1;
  double get zoom => _zoom;
  int get zoomPercent => (_zoom * 100).round();
  bool get isFullscreen => _isFullscreen;
  String get currentPageAsset => pages[_currentPage % pages.length];

  String pageAssetAt(int index) => pages[index % pages.length];

  static const List<String> _defaultPages = [
    AssetsManager.pdfPage1,
    AssetsManager.pdfPage2,
    AssetsManager.pdfPage3,
    AssetsManager.pdfPage4,
  ];

  void selectPage(int index) {
    if (index < 0 || index >= totalPages) return;
    if (_currentPage == index) return;
    _currentPage = index;
    notifyListeners();
  }

  void zoomIn() {
    _zoom = (_zoom + 0.1).clamp(0.5, 2.0);
    notifyListeners();
  }

  void zoomOut() {
    _zoom = (_zoom - 0.1).clamp(0.5, 2.0);
    notifyListeners();
  }

  void toggleFullscreen() {
    _isFullscreen = !_isFullscreen;
    notifyListeners();
  }
}
