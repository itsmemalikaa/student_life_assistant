/// Model buku dari Open Library.
class Book {
  const Book({
    required this.title,
    required this.authors,
    required this.coverUrl,
    required this.year,
    required this.editions,
  });

  final String title;
  final String authors;
  final String coverUrl;
  final String year;
  final String editions;

  /// Open Library: penulis, tahun, dan sampul bisa kosong.
  factory Book.fromJson(Map<String, dynamic> json) {
    final authors =
        (json['author_name'] as List?)?.join(', ') ?? 'Penulis tidak diketahui';
    final cover = json['cover_i'];
    return Book(
      title: json['title'] as String,
      authors: authors,
      coverUrl: cover == null
          ? ''
          : 'https://covers.openlibrary.org/b/id/$cover-M.jpg',
      year: '${json['first_publish_year'] ?? '-'}',
      editions: '${json['edition_count'] ?? '-'}',
    );
  }
}
