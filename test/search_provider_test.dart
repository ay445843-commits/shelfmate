import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmate/models/book.dart';
import 'package:shelfmate/providers/search_provider.dart';
import 'package:shelfmate/services/api_exception.dart';
import 'package:shelfmate/services/book_api_service.dart';

void main() {
  group('SearchProvider', () {
    test('publishes successful search results and trims the query', () async {
      final book = _book();
      final api = _FakeBookApi([
        <Book>[book]
      ]);
      final provider = SearchProvider(api);

      await provider.search('  dune  ');

      expect(api.lastQuery, 'dune');
      expect(provider.state, SearchState.success);
      expect(provider.results, [book]);
      provider.dispose();
    });

    test('publishes the empty state when the API returns no books', () async {
      final provider = SearchProvider(_FakeBookApi([<Book>[]]));

      await provider.search('unknown book');

      expect(provider.state, SearchState.empty);
      expect(provider.results, isEmpty);
      provider.dispose();
    });

    test('reports offline errors and retries the previous query', () async {
      final book = _book();
      final api = _FakeBookApi([
        const ApiException(ApiErrorType.offline, 'No internet connection.'),
        <Book>[book],
      ]);
      final provider = SearchProvider(api);

      await provider.search('dune');
      expect(provider.state, SearchState.error);
      expect(provider.error?.type, ApiErrorType.offline);

      await provider.retry();
      expect(provider.state, SearchState.success);
      expect(provider.results, [book]);
      expect(api.calls, 2);
      expect(api.lastQuery, 'dune');
      provider.dispose();
    });

    test('keeps timeout errors distinct for the retry UI', () async {
      final api = _FakeBookApi([
        const ApiException(ApiErrorType.timeout, 'The request timed out.'),
      ]);
      final provider = SearchProvider(api);

      await provider.search('dune');

      expect(provider.state, SearchState.error);
      expect(provider.error?.type, ApiErrorType.timeout);
      provider.dispose();
    });
  });
}

Book _book() => const Book(
      id: '/works/OL123W',
      title: 'Dune',
      authors: ['Frank Herbert'],
    );

class _FakeBookApi extends BookApiService {
  _FakeBookApi(this.outcomes);

  final List<Object> outcomes;
  int calls = 0;
  String? lastQuery;

  @override
  Future<List<Book>> searchBooks(String query, {int limit = 24}) async {
    calls++;
    lastQuery = query;
    final outcome = outcomes.removeAt(0);
    if (outcome is ApiException) throw outcome;
    return outcome as List<Book>;
  }
}
