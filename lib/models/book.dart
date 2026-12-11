class Book {
  final String id; // Open Library work key, e.g. /works/OL45804W
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? pages;
  final double? rating;

  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverId,
    this.pages,
    this.rating,
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['key'] as String,
        title: (json['title'] as String?) ?? 'Untitled',
        authors: ((json['author_name'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        firstPublishYear: json['first_publish_year'] as int?,
        coverId: json['cover_i'] as int?,
        pages: json['number_of_pages_median'] as int?,
        rating: (json['ratings_average'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'authors': authors,
        'firstPublishYear': firstPublishYear,
        'coverId': coverId,
        'pages': pages,
        'rating': rating,
      };

  factory Book.fromMap(Map<String, dynamic> m) => Book(
        id: m['id'] as String,
        title: m['title'] as String,
        authors: List<String>.from(m['authors'] ?? const []),
        firstPublishYear: m['firstPublishYear'] as int?,
        coverId: m['coverId'] as int?,
        pages: m['pages'] as int?,
        rating: (m['rating'] as num?)?.toDouble(),
      );

  String get authorsLabel => authors.isEmpty ? 'Unknown author' : authors.join(', ');

  String? coverUrl({String size = 'M'}) => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';

  /// Firestore-safe document id.
  String get docId => id.replaceAll('/', '_');
}
