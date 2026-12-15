import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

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
          const SnackBar(content: Text('Ketik minimal 3 huruf.')));
      return;
    }
    _query = query;
    _reload();
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  Widget _bookCard(Book book) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDetail(book),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: BookCover(
                      book.coverUrl,
                      size: box.maxHeight < 150 ? box.maxHeight : 150,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                book.authors,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Cari Buku')),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Judul atau topik, lalu Enter',
                ),
                onSubmitted: _searchBooks,
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Book>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingView();
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                        message: '${snapshot.error}', onRetry: _reload);
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const EmptyView(
                      icon: Icons.search_off,
                      title: 'Tidak ada data',
                      subtitle: 'Coba kata kunci lain.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 200,
                        mainAxisExtent: 270,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) => _bookCard(items[index]),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      );
}
