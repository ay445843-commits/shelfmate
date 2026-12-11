import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import 'api_exception.dart';

/// Talks to the live Open Library API (https://openlibrary.org).
class BookApiService {
  BookApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _timeout = Duration(seconds: 10);

  Future<List<Book>> searchBooks(String query, {int limit = 24}) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'limit': '$limit',
      'fields':
          'key,title,author_name,first_publish_year,cover_i,number_of_pages_median,ratings_average',
    });
    final json = await _getJson(uri);
    try {
      return (json['docs'] as List)
          .map((e) => Book.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ApiException(ApiErrorType.parse, 'Unexpected response format.');
    }
  }

  /// Returns the work description, or null when none exists.
  Future<String?> fetchDescription(String workKey) async {
    final json = await _getJson(Uri.https('openlibrary.org', '$workKey.json'));
    final d = json['description'];
    if (d is String) return d;
    if (d is Map) return d['value']?.toString();
    return null;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw ApiException(ApiErrorType.server, 'Server error (${res.statusCode}).');
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } on SocketException {
      throw const ApiException(ApiErrorType.offline, 'No internet connection.');
    } on http.ClientException {
      throw const ApiException(ApiErrorType.offline, 'No internet connection.');
    } on TimeoutException {
      throw const ApiException(ApiErrorType.timeout, 'The request timed out.');
    } on FormatException {
      throw const ApiException(ApiErrorType.parse, 'Unexpected response format.');
    }
  }
}
