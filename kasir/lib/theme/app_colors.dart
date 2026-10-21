import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  /// Warna utama: Deep Teal — hijau gelap premium
  static const Color primary = Color(0xFF005F5A);

  /// Warna utama lebih terang — untuk icon di dark bg
  static const Color primaryLight = Color(0xFF7DD6CE);

  /// Aksen mint segar
  static const Color accent = Color(0xFF7DD6CE);

  /// Hijau mint medium — untuk badge, pill, hover
  static const Color mint = Color(0xFF80CBC4);

  /// Hijau pastel sangat muda — card tint
  static const Color pastelMint = Color(0xFFB2DFDB);

  /// Hijau pastel paling muda — background section
  static const Color pastelMintLight = Color(0xFFE0F2F1);

  /// Hijau emerald — untuk indikator sukses/stok sehat
  static const Color emerald = Color(0xFF10B981);

  /// Teal gelap — untuk teks di atas background terang
  static const Color tealDark = Color(0xFF0A2B27);

  /// Teal medium — untuk sub-teks
  static const Color tealMedium = Color(0xFF2C5E5A);

  /// Orange pastel — aksen hangat untuk highlight
  static const Color peach = Color(0xFFFF8847);

  /// Kuning pastel — untuk badge/warning ringan
  static const Color pastelYellow = Color(0xFFFFF3E0);

  /// Biru pastel — untuk info/secondary accent
  static const Color pastelBlue = Color(0xFFA8C4D4);

  /// Hijau pastel untuk stok sehat
  static const Color pastelGreen = Color(0xFFE8F5E9);

  /// Merah pastel — stok kritis / error ringan
  static const Color pastelRed = Color(0xFFFFEBEE);

  /// Lavender — aksen dekoratif
  static const Color lavender = Color(0xFF9B90C2);

  // Surfaces & Background

  /// Background halaman utama — off-white dengan hint hijau
  static const Color background = Color(0xFFF8F9FF);

  /// Surface terendah (card putih bersih)
  static const Color surfaceLowest = Color(0xFFFFFFFF);

  /// Surface rendah — kartu sedikit tinted hijau
  static const Color surfaceLow = Color(0xFFEFF4FF);

  /// Surface sedang — section background
  static const Color surfaceMid = Color(0xFFDCE9FF);

  /// Surface tinggi — hover/active state
  static const Color surfaceHigh = Color(0xFFD0E1FD);

  // Text

  /// Teks utama — slate gelap (Deep Navy)
  static const Color textPrimary = Color(0xFF0B1C30);

  /// Teks sekunder — abu-abu kehijauan
  static const Color textSecondary = Color(0xFF3E4948);

  /// Teks tertier — untuk placeholder
  static const Color textTertiary = Color(0xFF94A3B8);

  // Border & Divider

  /// Border outline
  static const Color outline = Color(0xFFBDC9C7);

  /// Divider tipis
  static const Color divider = Color(0xFFE2E8F0);

  // Status Colors

  /// Sukses / Selesai — hijau
  static const Color success = Color(0xFF2E7D32);

  /// Warning / Pending — orange
  static const Color warning = Color(0xFFE65100);

  /// Error / Gagal
  static const Color error = Color(0xFFBA1A1A);

  /// Info — biru
  static const Color info = Color(0xFF0071E3);

  // DARK MODE — Green Teal Dark

  /// Primary di dark mode — mint terang agar kontras
  static const Color darkPrimary = Color(0xFF7DD6CE);

  /// Aksen di dark mode
  static const Color darkAccent = Color(0xFF99F2EA);

  /// Background dark — hitam pekat (sama seperti produk_screen)
  static const Color darkBackground = Color(0xFF0C0C0E);

  /// Card dark — hitam gelap
  static const Color darkCard = Color(0xFF141416);

  /// Sidebar dark
  static const Color darkSidebar = Color(0xFF1A1A1E);

  /// Surface rendah dark — modal/bottom sheet
  static const Color darkSurfaceLow = Color(0xFF1A1A1E);

  /// Surface tinggi dark — hover/active state
  static const Color darkSurfaceHigh = Color(0xFF232326);

  /// Teks di dark mode
  static const Color darkTextPrimary = Color(0xFFFFFFFF);

  /// Teks sekunder dark
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  /// Border dark
  static const Color darkOutline = Color(0xFF232326);

  /// Secondary dark — peach terang
  static const Color darkSecondary = Color(0xFFFFB692);

  /// Gradient utama: Deep Teal → Mint
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF005F5A), Color(0xFF7DD6CE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient hangat: Teal → Emerald
  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFF005F5A), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient sejuk: Mint → Pastel Mint
  static const LinearGradient coolGradient = LinearGradient(
    colors: [Color(0xFF80CBC4), Color(0xFFB2DFDB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient background lembut
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8F9FF), Color(0xFFE0F2F1)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Gradient header/hero card
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF005F5A), Color(0xFF7DD6CE), Color(0xFF80CBC4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient dark mode
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF7DD6CE), Color(0xFF99F2EA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient hero dark — hitam ke hitam sedikit lebih terang
  static const LinearGradient heroDarkGradient = LinearGradient(
    colors: [Color(0xFF0C0C0E), Color(0xFF1A1A1E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient hero light
  static const LinearGradient heroLightGradient = LinearGradient(
    colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ADAPTIVE HELPER — Pilih warna sesuai mode (dark/light)

  static _AdaptiveColors adaptive(bool isDark) => _AdaptiveColors(isDark);

  // THEME DATA — Gunakan di MaterialApp.theme

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primary,
        primaryContainer: pastelMintLight,
        secondary: mint,
        secondaryContainer: pastelMint,
        surface: surfaceLowest,
        error: error,
        onPrimary: Colors.white,
        onSecondary: tealDark,
        onSurface: textPrimary,
        onError: Colors.white,
        outline: outline,
        outlineVariant: divider,
      ),
      scaffoldBackgroundColor: background,
      cardColor: surfaceLowest,
      dividerColor: divider,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 1.8),
        ),
        hintStyle: const TextStyle(color: textTertiary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      textTheme: const TextTheme(
        displayLarge:
            TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        displayMedium:
            TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        labelLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceLow,
        selectedColor: primary.withValues(alpha: 0.15),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 13),
        side: const BorderSide(color: outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        primaryContainer: Color(0xFF1A1A1E),
        secondary: darkAccent,
        secondaryContainer: darkSurfaceLow,
        surface: darkCard,
        error: Color(0xFFFFB4AB),
        onPrimary: darkBackground,
        onSecondary: darkBackground,
        onSurface: darkTextPrimary,
        onError: darkBackground,
        outline: darkOutline,
        outlineVariant: Color(0xFF232326),
      ),
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkCard,
      dividerColor: darkOutline,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkOutline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkOutline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: darkPrimary, width: 1.8),
        ),
        hintStyle: const TextStyle(color: darkTextSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      textTheme: const TextTheme(
        displayLarge:
            TextStyle(color: darkTextPrimary, fontWeight: FontWeight.bold),
        displayMedium:
            TextStyle(color: darkTextPrimary, fontWeight: FontWeight.bold),
        titleLarge:
            TextStyle(color: darkTextPrimary, fontWeight: FontWeight.w600),
        titleMedium:
            TextStyle(color: darkTextPrimary, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: darkTextPrimary),
        bodyMedium: TextStyle(color: darkTextSecondary),
        labelLarge:
            TextStyle(color: darkTextPrimary, fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimary,
          foregroundColor: darkBackground,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
    );
  }
}

// _AdaptiveColors — Helper internal untuk memilih warna sesuai tema
// Contoh: AppColors.adaptive(isDark).primary
class _AdaptiveColors {
  final bool isDark;
  const _AdaptiveColors(this.isDark);

  Color get primary => isDark ? AppColors.darkPrimary : AppColors.primary;
  Color get accent => isDark ? AppColors.darkAccent : AppColors.accent;
  Color get background =>
      isDark ? AppColors.darkBackground : AppColors.background;
  Color get card => isDark ? AppColors.darkCard : AppColors.surfaceLowest;
  Color get surfaceLow =>
      isDark ? AppColors.darkSurfaceLow : AppColors.surfaceLow;
  Color get surfaceMid =>
      isDark ? AppColors.darkSurfaceHigh : AppColors.surfaceMid;
  Color get surfaceHigh =>
      isDark ? AppColors.darkSurfaceHigh : AppColors.surfaceHigh;
  Color get textPrimary =>
      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSecondary =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get textTertiary =>
      isDark ? AppColors.darkTextSecondary : AppColors.textTertiary;
  Color get outline => isDark ? AppColors.darkOutline : AppColors.outline;
  Color get divider => isDark ? AppColors.darkOutline : AppColors.divider;
  Color get success => AppColors.success;
  Color get warning => AppColors.warning;
  Color get error => isDark ? const Color(0xFFFFB4AB) : AppColors.error;
  Color get info => AppColors.info;
  Color get peach => isDark ? AppColors.darkSecondary : AppColors.peach;
  Color get lavender => AppColors.lavender;
  Color get pastelBlue => AppColors.pastelBlue;
  Color get pastelGreen => AppColors.pastelGreen;
  Color get pastelRed => AppColors.pastelRed;
  Color get pastelYellow => AppColors.pastelYellow;
  Color get mint => isDark ? AppColors.darkPrimary : AppColors.mint;
  Color get emerald => AppColors.emerald;
  Color get tealDark => isDark ? AppColors.darkTextPrimary : AppColors.tealDark;
  Color get tealMedium =>
      isDark ? AppColors.darkTextSecondary : AppColors.tealMedium;

  LinearGradient get primaryGradient =>
      isDark ? AppColors.darkGradient : AppColors.primaryGradient;
  LinearGradient get heroGradient =>
      isDark ? AppColors.heroDarkGradient : AppColors.heroLightGradient;
  LinearGradient get warmGradient => AppColors.warmGradient;
  LinearGradient get coolGradient => AppColors.coolGradient;
  LinearGradient get backgroundGradient => AppColors.backgroundGradient;
}
