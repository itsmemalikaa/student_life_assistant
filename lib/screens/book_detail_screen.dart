import 'package:flutter/material.dart';

import '../widgets/header_bar.dart';
import 'package:flutter/painting.dart';

import '../models/book.dart';
import '../theme/app_theme.dart';
import '../widgets/decorations.dart' show FadeSlideIn;

/// Sampul buku dengan sudut halus. Bila tidak ada gambar (atau gagal
/// dimuat), tampil ikon buku sebagai pengganti. [size] = tinggi sampul.
class BookCover extends StatelessWidget {
  const BookCover(this.url, {super.key, required this.size});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.rose.withAlpha(120),
      alignment: Alignment.center,
      child: Icon(
        Icons.menu_book_outlined,
        size: size / 3,
        color: AppColors.wineDark,
      ),
    );
    return SizedBox(
      width: size * 0.7,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: url.isEmpty
            ? fallback
            : Image.network(
                url,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (context, error, stack) => fallback,
              ),
      ),
    );
  }
}

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: HeaderBar(title: const Text('Detail Buku')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                FadeSlideIn(
                  order: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      color: AppColors.rose.withAlpha(90),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.ink.withAlpha(60),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: BookCover(book.coverUrl, size: 240),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FadeSlideIn(
                  order: 1,
                  child: Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      color: isDark ? AppColors.rose : AppColors.wineDark,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FadeSlideIn(
                  order: 1,
                  child: Text(
                    book.authors,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 15),
                  ),
                ),
                const SizedBox(height: 24),
                FadeSlideIn(
                  order: 2,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _InfoLine(label: 'Penulis', value: book.authors),
                          const Divider(height: 28),
                          _InfoLine(
                            label: 'Terbit pertama',
                            value: book.year,
                          ),
                          const Divider(height: 28),
                          _InfoLine(
                            label: 'Jumlah edisi',
                            value: book.editions,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Sumber data: Open Library',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali ke daftar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(
              color: muted,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.3),
          ),
        ),
      ],
    );
  }
}
