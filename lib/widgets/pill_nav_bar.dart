import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'notch_nav_bar.dart' show NavItem;

/// Navigasi bawah melayang berbentuk kapsul. Tab aktif ditandai dengan
/// "pill" putih yang terangkat, tab lain berwarna abu keunguan.
class PillNavBar extends StatelessWidget {
  const PillNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xF21F1B45) : const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? const Color(0x22FFFFFF) : const Color(0xFFE8E5F7),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x335B4CC4),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _PillItem(
                item: items[i],
                active: i == selectedIndex,
                isDark: isDark,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({
    required this.item,
    required this.active,
    required this.isDark,
    required this.onTap,
  });

  final NavItem item;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? Colors.white : AppColors.ink;
    const idleColor = Color(0xFF8F8BB5);
    final color = active ? activeColor : idleColor;

    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active
                ? (isDark ? const Color(0xFF2E2A66) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x225B4CC4),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 24, color: color),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
