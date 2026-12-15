import 'package:flutter/material.dart';

import '../widgets/header_bar.dart';

import '../models/external_todo.dart';
import '../services/external_todo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

/// External Task Feed: data dari REST API JSONPlaceholder.
/// State: LOADING, SUCCESS, EMPTY, ERROR (+ retry).
class ExternalTaskScreen extends StatefulWidget {
  const ExternalTaskScreen({super.key});

  @override
  State<ExternalTaskScreen> createState() => _ExternalTaskScreenState();
}

class _ExternalTaskScreenState extends State<ExternalTaskScreen> {
  final ExternalTodoService _service = ExternalTodoService();

  List<ExternalTodo> _todos = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTodos(); // otomatis mengambil data saat screen dibuka
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _loadTodos({bool simulateFailure = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final todos = await _service.fetchTodos(simulateFailure: simulateFailure);
      if (!mounted) return;
      setState(() => _todos = todos);
    } on ExternalTodoException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Data eksternal belum dapat dimuat. Periksa koneksi dan coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HeaderBar(
        title: const Text('Tugas Eksternal'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : () => _loadTodos(),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'fail') _loadTodos(simulateFailure: true);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'fail',
                child: Text('Uji kondisi gagal (endpoint salah)'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  /// Decision flow seperti materi:
  /// loading -> error + retry -> empty -> success
  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView(message: 'Mengambil data dari REST API...');
    }
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadTodos);
    }
    if (_todos.isEmpty) {
      return const EmptyView(
        icon: Icons.cloud_queue,
        title: 'Belum ada data eksternal',
        subtitle: 'Tekan tombol muat ulang.',
      );
    }

    final doneCount = _todos.where((t) => t.completed).length;
    final total = _todos.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tile =
        isDark ? const Color(0x1AFFFFFF) : const Color(0xFFF6F5FB);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return RefreshIndicator(
      onRefresh: _loadTodos,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            itemCount: total + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                // Banner ringkasan bergaya kartu progres.
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.wineDark,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0x26FFFFFF),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.cloud_done_outlined,
                          color: AppColors.mustard,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$total tugas dari REST API',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$doneCount selesai \u2022 jsonplaceholder.typicode.com',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xCCFFFFFF)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              final todo = _todos[index - 1];
              final done = todo.completed;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tile,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.sage
                            : AppColors.rose,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        done
                            ? Icons.task_alt_rounded
                            : Icons.pending_actions_outlined,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            todo.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tugas eksternal #${todo.id}',
                            style: TextStyle(fontSize: 12.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: done
                            ? const Color(0xFF2FAE6C)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: done
                              ? const Color(0xFF2FAE6C)
                              : AppColors.coral,
                        ),
                      ),
                      child: Text(
                        done ? 'Selesai' : 'Terbuka',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: done ? Colors.white : AppColors.wine,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
