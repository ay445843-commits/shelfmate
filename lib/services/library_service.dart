import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';
import '../models/library_entry.dart';

/// Firestore layout: users/{uid}/library/{bookDocId}
class LibraryService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('library');

  Stream<List<LibraryEntry>> watch(String uid) => _col(uid)
      .orderBy('addedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => LibraryEntry.fromMap(d.data())).toList());

  Future<void> upsert(String uid, LibraryEntry e) =>
      _col(uid).doc(e.book.docId).set(e.toMap());

  Future<void> remove(String uid, Book b) => _col(uid).doc(b.docId).delete();
}
