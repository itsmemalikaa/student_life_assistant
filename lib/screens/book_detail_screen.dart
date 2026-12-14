import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';

import '../models/book.dart';

class BookCover extends StatelessWidget {
  const BookCover(this.url, {super.key, required this.size});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.image_not_supported_outlined, size: size / 2);
    return SizedBox(
      width: size,
      height: size,
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.contain,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stack) => fallback,
            ),
    );
  }
}

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Detail Buku')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Center(child: BookCover(book.coverUrl, size: 220)),
          const SizedBox(height: 16),
          Text(book.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ListTile(title: const Text('Penulis'), subtitle: Text(book.authors)),
          ListTile(
              title: const Text('Terbit pertama'), subtitle: Text(book.year)),
          ListTile(
              title: const Text('Jumlah edisi'), subtitle: Text(book.editions)),
        ]),
      );
}
