import 'package:flutter/material.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';

class SearchViewModel extends ChangeNotifier {
  SearchViewModel({String initialQuery = ''}) {
    _query = initialQuery;
    _controller = TextEditingController(text: initialQuery);
    _controller.addListener(_onTextChanged);
  }

  late final TextEditingController _controller;
  String _query = '';

  TextEditingController get controller => _controller;
  String get query => _query;
  bool get hasQuery => _query.trim().isNotEmpty;

  List<String> get suggestions {
    final q = _query.trim();
    if (q.isEmpty) return const [];
    return CatalogDemoData.suggestionKeys;
  }

  void _onTextChanged() {
    final next = _controller.text;
    if (next == _query) return;
    _query = next;
    notifyListeners();
  }

  void clear() {
    _controller.clear();
  }

  void applySuggestion(String suggestionText) {
    _controller.text = suggestionText;
    _controller.selection = TextSelection.collapsed(
      offset: suggestionText.length,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }
}
