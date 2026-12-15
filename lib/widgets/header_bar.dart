import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const _headerTop = Color(0xFF5B4CC4);
const _headerBottom = Color(0xFF7A6BE0);

/// Pengganti AppBar bergaya referensi: header gradasi ungu dengan sudut
/// bawah membulat, tombol bulat transparan, dan judul putih tebal.
///
/// Dipakai di slot `Scaffold.appBar` seperti AppBar biasa.
class HeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const HeaderBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;

  // Scaffold menambahkan tinggi status bar sendiri di atas nilai ini.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 24);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    Widget? lead = leading;
    if (lead == null && automaticallyImplyLeading && canPop) {
      lead = IconButton(
        tooltip: 'Kembali',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }

    final glass = IconButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: const Color(0x33FFFFFF),
      side: const BorderSide(color: Color(0x00000000)),
    );

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_headerTop, _headerBottom],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x335B4CC4),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
          child: IconTheme(
            data: const IconThemeData(color: Colors.white),
            child: IconButtonTheme(
              data: IconButtonThemeData(style: glass),
              child: Row(
                children: [
                  if (lead != null) ...[lead, const SizedBox(width: 12)],
                  if (lead == null) const SizedBox(width: 8),
                  Expanded(
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        fontFamily: AppFonts.title,
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: title ?? const SizedBox.shrink(),
                    ),
                  ),
                  for (final a in actions) ...[a, const SizedBox(width: 6)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kerangka halaman masuk (sambutan, perkenalan, pilih pengguna):
/// latar gradasi ungu, ikon + judul putih, dan kartu putih berisi [child].
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.child,
    this.onBack,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_headerTop, _headerBottom, Color(0xFFB9AFF0)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(icon, size: 44, color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xDDFFFFFF),
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1F1B45)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33362B8C),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (onBack != null)
                Positioned(
                  left: 12,
                  top: 8,
                  child: IconButton(
                    tooltip: 'Kembali',
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0x33FFFFFF),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: onBack,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
