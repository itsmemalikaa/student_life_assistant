import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookException implements Exception {
  const BookException(this.message);
  final String message;

  @override
  String toString() => message;
}

class BookService {
  BookService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Book>> search(String query) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'limit': '20',
      'fields': 'title,author_name,first_publish_year,cover_i,edition_count',
    });
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw BookException(
            'Gagal mengambil data (HTTP ${response.statusCode}).');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return [
        for (final e in data['docs'] as List)
          Book.fromJson(e as Map<String, dynamic>)
      ];
    } on TimeoutException {
      throw const BookException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw const BookException('Tidak dapat terhubung. Periksa internet.');
    }
  }

  void dispose() => _client.close();
}
