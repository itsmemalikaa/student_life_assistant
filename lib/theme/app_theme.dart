import 'package:flutter/material.dart';

import 'page_transitions.dart';

/// Palet warna dominan pink ala "soft clay studio": lembut dan ceria.
/// Semua warna dikumpulkan di satu tempat supaya mudah diganti.
class AppColors {
  static const wine = Color(0xFF5B4CC4); // indigo utama (tombol, tab aktif)
  static const wineDark = Color(0xFF362B8C); // indigo gelap, judul
  static const rose = Color(0xFFDCD6F7); // lavender lembut
  static const mustard = Color(0xFFFFD6AD); // peach lembut (aksen)
  static const sage = Color(0xFFC9E8D6); // hijau mint (aksen)
  static const coral = Color(0xFF9A8CEB); // ungu muda

  // Warna pendukung
  static const cream = Color(0xFFF5F3FF); // latar belakang lavender muda
  static const paper = Color(0xFFFFFFFF); // warna kartu
  static const ink = Color(0xFF1E1B4B); // teks gelap (navy indigo)
  static const forest = Color(0xFF2D6A4F); // teks di atas mint
  static const cocoa = Color(0xFF8A4A12); // teks di atas peach
  static const white15 = Color(0x26FFFFFF); // putih transparan 15%
  static const white30 = Color(0x4DFFFFFF); // putih transparan 30%
}

/// Font yang dipakai aplikasi (dibundel di assets/fonts).
class AppFonts {
  static const body = 'Nunito'; // teks biasa, bulat & mudah dibaca
  static const title = 'Nunito'; // judul tebal, bersih & formal
  static const script = 'DancingScript'; // tulisan sambung untuk nama & pesan
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.wine,
    ).copyWith(
      primary: AppColors.wine,
      onPrimary: Colors.white,
      primaryContainer: AppColors.rose,
      onPrimaryContainer: AppColors.wineDark,
      secondary: AppColors.forest,
      secondaryContainer: AppColors.sage,
      onSecondaryContainer: AppColors.forest,
      tertiary: AppColors.coral,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.mustard,
      onTertiaryContainer: AppColors.cocoa,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
    );
    return _build(scheme, cardColor: AppColors.paper);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.wine,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.rose,
      onPrimary: AppColors.wineDark,
      primaryContainer: AppColors.wineDark,
      onPrimaryContainer: AppColors.rose,
      secondaryContainer: AppColors.forest,
      onSecondaryContainer: AppColors.sage,
      tertiary: AppColors.wine,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.cocoa,
      onTertiaryContainer: AppColors.mustard,
      surface: const Color(0xFF14112B),
    );
    return _build(scheme, cardColor: const Color(0xFF1F1B45));
  }

  static ThemeData _build(ColorScheme scheme, {required Color cardColor}) {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.body,
      // Transparan supaya latar gradasi (GradientBackground) terlihat.
      scaffoldBackgroundColor: Colors.transparent,
      // Transisi halus untuk semua perpindahan halaman (push/pop).
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const SmoothPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.title,
          color: scheme.brightness == Brightness.light
              ? AppColors.wineDark
              : AppColors.rose,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 2,
        shadowColor: const Color(0x335B4CC4),
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
          color: scheme.brightness == Brightness.light
              ? const Color(0xFFE3DFF6)
              : scheme.primaryContainer,
          width: 1.2,
        ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: rounded,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primaryContainer),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primaryContainer),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.wineDark,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: AppColors.mustard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
      ),
    );
  }
}
