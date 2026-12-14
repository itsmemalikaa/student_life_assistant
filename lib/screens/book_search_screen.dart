import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _service = BookService();
  late Future<List<Book>> _future;
  String _query = 'flutter';

  @override
  void initState() {
    super.initState();
    _future = _service.search(_query);
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Cari Buku')),
        body: SafeArea(
          child: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        child: ListTile(
                          leading: BookCover(item.coverUrl, size: 52),
                          title: Text(item.title),
                          subtitle: Text(item.authors),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(book: item),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
          ]),
        ),
      );
}
