import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../theme/app_theme.dart';
import '../widgets/decorations.dart' show FadeSlideIn;
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

const _suggestions = [
  'Kriptografi',
  'Flutter',
  'Kecerdasan Buatan',
  'Data Mining',
  'Basis Data',
  'Desain Antarmuka',
];

/// Pencarian buku (Open Library). [initialQuery] dipakai saat dibuka dari
/// detail tugas, misalnya nama mata kuliah.
class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _service = BookService();
  late final TextEditingController _controller;
  late Future<List<Book>> _future;
  late String _query;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery?.trim() ?? '';
    _query = initial.length >= 3 ? initial : 'flutter';
    _controller = TextEditingController(text: _query);
    _future = _service.search(_query);
  }

  @override
  void dispose() {
    _controller.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final next = _service.search(_query);
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  void _searchBooks(String value) {
    final query = value.trim();
    if (query.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Masukkan minimal 3 karakter.')));
      return;
    }
    FocusScope.of(context).unfocus();
    _query = query;
    _reload();
  }

  void _useSuggestion(String text) {
    _controller.text = text;
    _searchBooks(text);
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  String _friendlyError(Object? error) => error is BookException
      ? error.message
      : 'Data buku belum dapat dimuat. Silakan coba kembali.';

  Widget _header(BuildContext context, bool isDark) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'REFERENSI PUSTAKA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              color: isDark ? AppColors.coral : AppColors.wine,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pencarian Buku',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.rose : AppColors.wineDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Telusuri literatur pendukung tugas Anda melalui katalog '
            'Open Library.',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget _suggestionChips(bool isDark) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _suggestions.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, i) => ActionChip(
            label: Text(_suggestions[i]),
            backgroundColor: Colors.transparent,
            side: BorderSide(color: AppColors.wine.withAlpha(110)),
            labelStyle: TextStyle(
              color: isDark ? AppColors.rose : AppColors.wineDark,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            onPressed: () => _useSuggestion(_suggestions[i]),
          ),
        ),
      );

  Widget _bookCard(BuildContext context, Book book, int index) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return FadeSlideIn(
      order: index < 6 ? index : 0,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDetail(book),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.rose.withAlpha(70),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) => Center(
                        child: BookCover(
                          book.coverUrl,
                          size: math.min(box.maxHeight, box.maxWidth / 0.7),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  book.authors,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _results() => FutureBuilder<List<Book>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Memuat data buku...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: _friendlyError(snapshot.error),
              onRetry: _reload,
            );
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.search_off_rounded,
              title: 'Buku tidak ditemukan',
              subtitle: 'Periksa kata kunci Anda atau pilih salah satu '
                  'topik di atas.',
            );
          }
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${items.length} hasil untuk "$_query"',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _reload,
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisExtent: 310,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) =>
                      _bookCard(context, items[i], i),
                ),
              ),
            ),
          ]);
        },
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Buku')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(children: [
              _header(context, isDark),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: 'Masukkan judul, penulis, atau topik',
                    suffixIcon: IconButton(
                      tooltip: 'Cari',
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: () => _searchBooks(_controller.text),
                    ),
                  ),
                  onSubmitted: _searchBooks,
                ),
              ),
              _suggestionChips(isDark),
              Expanded(child: _results()),
            ]),
          ),
        ),
      ),
    );
  }
}
