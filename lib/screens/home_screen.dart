import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../state/account_controller.dart';
import '../state/preferences_controller.dart';
import '../state/task_controller.dart';
import '../state/transaction_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bouncy.dart';
import '../widgets/decorations.dart' show FadeSlideIn;
import '../widgets/task_card.dart';
import 'book_search_screen.dart';
import 'external_task_screen.dart';
import 'finance/transaction_form_screen.dart';
import 'profile_screen.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

/// Beranda: header gradasi ungu (sapaan, statistik, progres) dan lembar putih
/// di bawahnya berisi akses cepat serta tugas terdekat.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.tasks,
    required this.finance,
    required this.preferences,
    required this.accounts,
    required this.onSwitchUser,
    required this.onSelectTab,
  });

  final TaskController tasks;
  final TransactionController finance;
  final PreferencesController preferences;
  final AccountController accounts;
  final VoidCallback onSwitchUser; // keluar & ganti pengguna
  final ValueChanged<int> onSelectTab; // pindah tab di navigasi bawah

  static const _headerTop = Color(0xFF5B4CC4);
  static const _headerBottom = Color(0xFF7A6BE0);
  static const _maxWidth = 720.0;

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openProfile(BuildContext context) {
    _push(
      context,
      ProfileScreen(
        preferences: preferences,
        tasks: tasks,
        accounts: accounts,
        onSwitchUser: onSwitchUser,
      ),
    );
  }

  void _openTask(BuildContext context, TaskItem task) {
    _push(context, TaskDetailScreen(task: task, controller: tasks));
  }

  Future<void> _addTask(BuildContext context) async {
    final newTask = await Navigator.of(context).push<TaskItem>(
      MaterialPageRoute(builder: (_) => const TaskFormScreen()),
    );
    if (newTask == null) return;
    await tasks.add(newTask);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tugas "${newTask.title}" ditambahkan')),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  int get _urgentCount => tasks.isLoading
      ? 0
      : tasks.tasks.where((t) => t.needsAttention()).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([tasks, finance, preferences]),
        builder: (context, _) => ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeaderPanel(context),
            _buildSheet(context),
          ],
        ),
      ),
    );
  }

  // ---------------- Header gradasi ----------------
  Widget _buildHeaderPanel(BuildContext context) {
    final name = preferences.value.displayName;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_headerTop, _headerBottom],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideIn(order: 0, child: _buildTopBar(context, name)),
                  const SizedBox(height: 24),
                  FadeSlideIn(
                    order: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $name',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_greeting()}. Semoga harimu produktif.',
                          style: const TextStyle(color: Color(0xCCFFFFFF)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeSlideIn(order: 2, child: _buildStats(context)),
                  const SizedBox(height: 16),
                  FadeSlideIn(order: 3, child: _buildProgressBanner(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, String name) {
    final urgent = _urgentCount;
    return Row(
      children: [
        Material(
          color: const Color(0x33FFFFFF),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _openProfile(context),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: const Color(0x33FFFFFF),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Tugas mendesak',
                onPressed: () => onSelectTab(1),
                icon: Badge(
                  isLabelVisible: urgent > 0,
                  backgroundColor: const Color(0xFFFF5A5F),
                  label: Text('$urgent'),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Cari buku',
                onPressed: () => _push(context, const BookSearchScreen()),
                icon: const Icon(
                  Icons.menu_book_outlined,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStats(BuildContext context) {
    final loading = tasks.isLoading;
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.assignment_outlined,
            color: AppColors.wine,
            label: 'Tugas',
            value: loading ? '...' : '${tasks.pendingCount}',
            unit: 'belum selesai',
            onTap: () => onSelectTab(1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.notifications_active_outlined,
            color: const Color(0xFFE0594B),
            label: 'Mendesak',
            value: loading ? '...' : '$_urgentCount',
            unit: 'tugas',
            onTap: () => onSelectTab(1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.forest,
            label: 'Saldo',
            value: finance.isLoading ? '...' : formatRupiah(finance.balance),
            unit: 'saat ini',
            onTap: () => onSelectTab(3),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBanner(BuildContext context) {
    final loading = tasks.isLoading;
    final total = tasks.totalCount;
    final done = tasks.completedCount;
    final pending = tasks.pendingCount;
    final next = loading ? null : tasks.recommendation;

    return Material(
      color: AppColors.wineDark,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: next == null
            ? () => onSelectTab(1)
            : () => _openTask(context, next),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  color: AppColors.mustard,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Progres tugas',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          loading ? '...' : '$done/$total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _SegmentBar(total: total, done: done),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          loading ? 'Memuat...' : '$pending tugas tersisa',
                        ),
                        if (next != null) _InfoChip('Berikutnya: ${next.title}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Lembar putih ----------------
  Widget _buildSheet(BuildContext context) {
    final cardColor = Theme.of(context).cardTheme.color ?? Colors.white;
    return Container(
      color: _headerBottom,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideIn(order: 4, child: _buildQuickAccess(context)),
                  const SizedBox(height: 28),
                  FadeSlideIn(order: 5, child: _buildTaskList(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: isDark ? AppColors.rose : AppColors.wineDark,
      ),
    );
  }

  Widget _buildQuickAccess(BuildContext context) {
    final chips = [
      _QuickChip(
        icon: Icons.menu_book_outlined,
        color: AppColors.wine,
        label: 'Cari Buku',
        onTap: () => _push(context, const BookSearchScreen()),
      ),
      _QuickChip(
        icon: Icons.cloud_outlined,
        color: const Color(0xFF3E7BD8),
        label: 'Tugas Eksternal',
        onTap: () => _push(context, const ExternalTaskScreen()),
      ),
      _QuickChip(
        icon: Icons.payments_outlined,
        color: AppColors.forest,
        label: 'Catat Uang',
        onTap: () => openTransactionForm(context, finance),
      ),
      _QuickChip(
        icon: Icons.calendar_month_outlined,
        color: AppColors.cocoa,
        label: 'Jadwal',
        onTap: () => onSelectTab(2),
      ),
      _QuickChip(
        icon: Icons.person_outline_rounded,
        color: AppColors.coral,
        label: 'Profil',
        onTap: () => _openProfile(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Akses cepat'),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: chips.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) => chips[index],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final upcoming = tasks.tasks.where((t) => !t.isDone).take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle(context, 'Tugas terdekat')),
            IconButton(
              tooltip: 'Lihat semua tugas',
              onPressed: () => onSelectTab(1),
              icon: Icon(Icons.grid_view_rounded, size: 20, color: muted),
            ),
            const SizedBox(width: 4),
            Material(
              color: isDark ? AppColors.rose : AppColors.ink,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _addTask(context),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.add_rounded,
                    size: 22,
                    color: isDark ? AppColors.ink : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (tasks.isLoading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (upcoming.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Tidak ada tugas yang tertunda.',
                style: TextStyle(color: muted),
              ),
            ),
          )
        else
          for (final task in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskCard(
                task: task,
                onTap: () => _openTask(context, task),
                onToggle: (done) => tasks.toggleDone(task.id, done),
              ),
            ),
      ],
    );
  }
}

// ======================================================================

/// Kartu statistik putih: ikon, label, nilai besar, dan satuan.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String unit;
  final VoidCallback onTap;

  static const _muted = Color(0xFF7A78A0);

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      child: Material(
        color: Colors.white,
        elevation: 4,
        shadowColor: const Color(0x33362B8C),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 28, color: color),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: _muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bar progres berupa beberapa segmen kapsul.
class _SegmentBar extends StatelessWidget {
  const _SegmentBar({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final segments = total < 1 ? 1 : (total > 8 ? 8 : total);
    final filled = total == 0 ? 0 : (done / total * segments).round();
    return Row(
      children: [
        for (var i = 0; i < segments; i++)
          Expanded(
            child: Container(
              height: 8,
              margin: EdgeInsets.only(right: i == segments - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: i < filled ? AppColors.mustard : const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Chip akses cepat: kotak ikon berwarna + label.
class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Bouncy(
      child: Material(
        color: tileColorOf(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark ? const Color(0x22FFFFFF) : const Color(0xFFEAE8F6),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withAlpha(36),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
