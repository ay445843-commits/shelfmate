import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmate/models/book.dart';

void main() {
  test('Book.fromJson parses Open Library search doc', () {
    final b = Book.fromJson({
      'key': '/works/OL45804W',
      'title': 'Fantastic Mr Fox',
      'author_name': ['Roald Dahl'],
      'first_publish_year': 1970,
      'cover_i': 12345,
    });
    expect(b.title, 'Fantastic Mr Fox');
    expect(b.authorsLabel, 'Roald Dahl');
    expect(b.docId, '_works_OL45804W');
    expect(b.coverUrl(), contains('12345-M.jpg'));
  });

  test('Book.fromJson tolerates missing fields', () {
    final b = Book.fromJson({'key': '/works/X'});
    expect(b.title, 'Untitled');
    expect(b.authorsLabel, 'Unknown author');
    expect(b.coverUrl(), isNull);
  });
}
