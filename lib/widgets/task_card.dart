import 'package:flutter/material.dart';

import '../logic/task_logic.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import 'bouncy.dart';

/// Warna latar tile (daftar tugas, chip) yang lembut dan netral.
Color tileColorOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0x1AFFFFFF)
        : const Color(0xFFF6F5FB);

/// Tile tugas: ikon berwarna sesuai prioritas, judul, keterangan,
/// dan lingkaran centang di kanan.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  final TaskItem task;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  static const _green = Color(0xFF2FAE6C);

  static Color colorFor(TaskItem task) {
    if (task.isDone) return const Color(0xFFECE9F7);
    return switch (task.priority) {
      TaskPriority.high => AppColors.rose,
      TaskPriority.medium => AppColors.mustard,
      TaskPriority.low => AppColors.sage,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Bouncy(scale: 0.98, child: _content(context));
  }

  Widget _content(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final urgent = task.needsAttention();

    return Material(
      color: tileColorOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? const Color(0x22FFFFFF) : const Color(0xFFEAE8F6),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colorFor(task),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  task.isDone
                      ? Icons.task_alt_rounded
                      : Icons.assignment_outlined,
                  color: AppColors.ink,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${task.course} • ${deadlineLabel(task)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: urgent && !task.isDone
                            ? (isDark ? AppColors.coral : AppColors.wine)
                            : scheme.onSurfaceVariant,
                        fontWeight: urgent && !task.isDone
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onToggle(!task.isDone),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isDone ? _green : Colors.transparent,
                    border: Border.all(
                      color: task.isDone ? _green : const Color(0xFFC9C6DE),
                      width: 2,
                    ),
                  ),
                  child: task.isDone
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
