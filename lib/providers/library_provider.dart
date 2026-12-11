import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/library_entry.dart';
import '../services/library_service.dart';

class LibraryProvider extends ChangeNotifier {
  LibraryProvider(this._service);
  final LibraryService _service;

  String? _uid;
  StreamSubscription<List<LibraryEntry>>? _sub;
  List<LibraryEntry> entries = [];
  String? error;

  void bind(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    entries = [];
    if (uid == null) {
      notifyListeners();
      return;
    }
    _sub = _service.watch(uid).listen((list) {
      entries = list;
      error = null;
      notifyListeners();
    }, onError: (e) {
      error = 'Could not load your library.';
      notifyListeners();
    });
  }

  LibraryEntry? entryFor(Book b) {
    for (final e in entries) {
      if (e.book.id == b.id) return e;
    }
    return null;
  }

  List<LibraryEntry> byStatus(ReadingStatus s) =>
      entries.where((e) => e.status == s).toList();

  Future<void> setStatus(Book b, ReadingStatus s) => _service.upsert(
      _uid!,
      LibraryEntry(
          book: b,
          status: s,
          myRating: entryFor(b)?.myRating,
          addedAt: entryFor(b)?.addedAt ?? DateTime.now()));

  Future<void> setRating(LibraryEntry e, int rating) => _service.upsert(
      _uid!,
      LibraryEntry(
          book: e.book, status: e.status, myRating: rating, addedAt: e.addedAt));

  Future<void> remove(Book b) => _service.remove(_uid!, b);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
