import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/api_exception.dart';
import '../services/book_api_service.dart';

enum SearchState { idle, loading, success, empty, error }

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._api);
  final BookApiService _api;

  SearchState state = SearchState.idle;
  List<Book> results = [];
  ApiException? error;
  String _lastQuery = '';

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    _lastQuery = q;
    state = SearchState.loading;
    error = null;
    results = [];
    notifyListeners();
    try {
      results = await _api.searchBooks(q);
      state = results.isEmpty ? SearchState.empty : SearchState.success;
    } on ApiException catch (e) {
      error = e;
      state = SearchState.error;
    }
    notifyListeners();
  }

  Future<void> retry() => search(_lastQuery);
}
