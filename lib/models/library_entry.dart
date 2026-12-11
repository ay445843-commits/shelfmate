import 'package:cloud_firestore/cloud_firestore.dart';
import 'book.dart';

enum ReadingStatus { wantToRead, reading, finished }

extension ReadingStatusX on ReadingStatus {
  String get label => switch (this) {
        ReadingStatus.wantToRead => 'Want to read',
        ReadingStatus.reading => 'Reading',
        ReadingStatus.finished => 'Finished',
      };
}

class LibraryEntry {
  final Book book;
  final ReadingStatus status;
  final int? myRating; // 1..5
  final DateTime addedAt;

  const LibraryEntry({
    required this.book,
    required this.status,
    this.myRating,
    required this.addedAt,
  });

  factory LibraryEntry.fromMap(Map<String, dynamic> m) => LibraryEntry(
        book: Book.fromMap(Map<String, dynamic>.from(m['book'])),
        status: ReadingStatus.values.byName(m['status'] as String),
        myRating: m['myRating'] as int?,
        addedAt: (m['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'book': book.toMap(),
        'status': status.name,
        'myRating': myRating,
        'addedAt': Timestamp.fromDate(addedAt),
      };
}
