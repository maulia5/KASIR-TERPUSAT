import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../theme/app_colors.dart';
import 'login_view.dart';
import 'pesanan_screen.dart';
import 'produk_screen.dart';
import 'riwayat_screen.dart';
import 'statistika_screen.dart';
import 'bagi_hasil_screen.dart';

class DashboardKantin extends StatefulWidget {
  const DashboardKantin({
    super.key,
    required this.userId,
    required this.username,
  });
  final int userId;
  final String username;
  @override
  State<DashboardKantin> createState() => _DashboardKantinState();
}

class _DashboardKantinState extends State<DashboardKantin> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showAllTokens = false;
  @override
  void initState() {
    super.initState();
    // Memuat data dari backend setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardKantinProvider>().loadDashboardData(widget.userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Dialog konfirmasi keluar (logout) dari aplikasi
  Future<void> _handleLogout() async {
    final colors = Theme.of(context).colorScheme;
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 300),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border:
                    Border.all(color: colors.outlineVariant.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colors.errorContainer.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: colors.errorContainer.withOpacity(0.3),
                              width: 1.5),
                        ),
                        child: Icon(
                          Icons.logout_rounded,
                          color: colors.error,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Title
                      Text(
                        "Keluar Akun",
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Content
                      Text(
                        "Apakah Anda yakin ingin keluar dari Food Byte?",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12.5,
                          color: colors.onSurface.withOpacity(0.7),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Actions
                      Row(
                        children: [
                          // Tombol Batal
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: BorderSide(
                                    color: colors.outline.withOpacity(0.3)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(
                                "Batal",
                                style: TextStyle(
                                  color: colors.onSurface.withOpacity(0.8),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Tombol Keluar
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.error,
                                foregroundColor: colors.onError,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                "Keluar",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (confirm == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardKantinProvider>();
    final isDark = provider.isDarkMode;
    final media = MediaQuery.of(context);
    final isDesktop = media.size.width >= 1024;
    // Skema warna dari AppColors terpusat (lib/theme/app_colors.dart)
    final c = AppColors.adaptive(isDark);
    final Color primaryColor = c.primary;
    final Color primaryContainer = c.surfaceMid;
    final Color onPrimaryContainer = c.textPrimary;
    final Color secondaryColor = c.peach;
    final Color secondaryContainer =
        isDark ? AppColors.darkSurfaceLow : const Color(0xFFFFE5E3);
    final Color onSecondaryContainer = c.textSecondary;
    final Color bgColor = c.background;
    final Color cardColor = c.card;
    final Color textColor = c.textPrimary;
    final Color subTextColor = c.textSecondary;
    final Color borderColor = c.outline;
    final Color sidebarColor = c.surfaceLow;
    final Color outlineVariantColor = c.divider;
    // Dynamic Theme lokal
    final customTheme = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bgColor,
      cardColor: cardColor,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: primaryColor,
              onPrimary: const Color(0xFF003734),
              primaryContainer: primaryContainer,
              onPrimaryContainer: onPrimaryContainer,
              secondary: secondaryColor,
              secondaryContainer: secondaryContainer,
              onSecondaryContainer: onSecondaryContainer,
              background: bgColor,
              surface: cardColor,
              error: const Color(0xFFFFB4AB),
              onError: const Color(0xFF690005),
              errorContainer: const Color(0xFF93000A),
              onErrorContainer: const Color(0xFFFFDAD6),
            )
          : ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              primaryContainer: primaryContainer,
              onPrimaryContainer: onPrimaryContainer,
              secondary: secondaryColor,
              secondaryContainer: secondaryContainer,
              onSecondaryContainer: onSecondaryContainer,
              background: bgColor,
              surface: cardColor,
              error: const Color(0xFFBA1A1A),
              onError: Colors.white,
              errorContainer: const Color(0xFFFFDAD6),
              onErrorContainer: const Color(0xFF93000A),
            ),
    );
    return Theme(
      data: customTheme,
      child: Scaffold(
        backgroundColor: bgColor,
        // Drawer khusus Mobile untuk akses Sidebar
        drawer: !isDesktop
            ? Drawer(
                child: Container(
                  color: sidebarColor,
                  child: _buildSidebar(
                    context,
                    isDark,
                    primaryColor,
                    sidebarColor,
                    outlineVariantColor,
                    isDrawer: true,
                  ),
                ),
              )
            : null,
        body: Row(
          children: [
            // Sidebar Kiri (Desktop)
            if (isDesktop)
              Container(
                width: 220,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: sidebarColor,
                  border: Border(
                    right: BorderSide(
                      color: outlineVariantColor.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                ),
                child: _buildSidebar(
                  context,
                  isDark,
                  primaryColor,
                  sidebarColor,
                  outlineVariantColor,
                ),
              ),
            // Konten Utama
            Expanded(
              child: SafeArea(
                child: Column(
                  children: [
                    // Header Bar (Search & Toolbar Kanan)
                    _buildHeader(
                      context,
                      provider,
                      isDark,
                      isDesktop,
                      textColor,
                      subTextColor,
                      cardColor,
                      outlineVariantColor,
                    ),
                    // Area Scrollable Konten Utama Dashboard
                    Expanded(
                      child: provider.loading
                          ? Center(
                              child: CircularProgressIndicator(
                                color: primaryColor,
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              padding: EdgeInsets.all(isDesktop ? 32 : 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 1. Welcome Banner Hero
                                  _buildWelcomeBanner(
                                    primaryColor,
                                    primaryContainer,
                                    onPrimaryContainer,
                                    secondaryContainer,
                                    onSecondaryContainer,
                                  ),
                                  const SizedBox(height: 20),
                                  // Early Warning System: Peringatan Dini Stok Menipis
                                  _buildStockEarlyWarningBanner(
                                    context,
                                    provider,
                                    isDark,
                                    primaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                  const SizedBox(height: 24),
                                  // 2. Konten Vertikal Terintegrasi (Single Column)
                                  _buildStatsGrid(
                                    provider,
                                    primaryColor,
                                    secondaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                  const SizedBox(height: 24),
                                  _buildQuickActionGrid(
                                    primaryColor,
                                    secondaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                  const SizedBox(height: 28),
                                  _buildProdukTerbaruGrid(
                                    provider,
                                    primaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                  const SizedBox(height: 28),
                                  _buildRiwayatTokenGrid(
                                    provider,
                                    primaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                  const SizedBox(height: 28),
                                  _buildRecentActivityFeed(
                                    provider,
                                    primaryColor,
                                    cardColor,
                                    borderColor,
                                    textColor,
                                    subTextColor,
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sidebar Assembly
  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color sidebarColor,
    Color outlineVariantColor, {
    bool isDrawer = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Branding Header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.restaurant,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Food Byte',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Text(
                      'Digital Food Court',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Tautan Navigasi Utama
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSidebarItem(
                  context,
                  'Beranda',
                  Icons.home_rounded,
                  true,
                  isDrawer,
                ),
                _buildSidebarRouteItem(
                  context,
                  'Produk',
                  Icons.restaurant_menu_rounded,
                  ProdukScreen(userId: widget.userId),
                  isDrawer,
                ),
                _buildSidebarRouteItem(
                  context,
                  'Pesanan',
                  Icons.shopping_cart_rounded,
                  PesananScreen(userId: widget.userId),
                  isDrawer,
                ),
                _buildSidebarRouteItem(
                  context,
                  'Statistika',
                  Icons.bar_chart_rounded,
                  StatistikaScreen(userId: widget.userId),
                  isDrawer,
                ),
                _buildSidebarRouteItem(
                  context,
                  'Bagi Hasil & Rekening',
                  Icons.account_balance_wallet_rounded,
                  BagiHasilScreen(userId: widget.userId),
                  isDrawer,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(
              color: outlineVariantColor.withOpacity(0.85),
              thickness: 1.5,
              height: 1.5,
            ),
          ),
          _buildSidebarActionItem(
            context,
            'Keluar',
            Icons.logout_rounded,
            colors.error,
            () {
              if (isDrawer) Navigator.pop(context);
              _handleLogout();
            },
          ),
        ],
      ),
    );
  }

  /// Sidebar Menu Item Active
  Widget _buildSidebarItem(
    BuildContext context,
    String title,
    IconData icon,
    bool isActive,
    bool isDrawer,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (isDrawer) Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: isActive
                  ? LinearGradient(
                      colors: [
                        colors.primary.withOpacity(0.12),
                        colors.primary.withOpacity(0.04)
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border(left: BorderSide(color: colors.primary, width: 3.5))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive
                      ? colors.primary
                      : colors.onSurfaceVariant.withOpacity(0.7),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 13.5,
                    color: isActive
                        ? colors.primary
                        : colors.onSurfaceVariant.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Sidebar Menu Item Navigator Link
  Widget _buildSidebarRouteItem(
    BuildContext context,
    String title,
    IconData icon,
    Widget targetScreen,
    bool isDrawer,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final dashboardProvider = context.read<DashboardKantinProvider>();
            if (isDrawer) Navigator.pop(context);
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => targetScreen),
            );
            if (!mounted) return;
            dashboardProvider.loadDashboardData(widget.userId);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: colors.onSurfaceVariant.withOpacity(0.7),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: colors.onSurfaceVariant.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Sidebar Menu Item Action Trigger (Logout/Bantuan)
  Widget _buildSidebarActionItem(
    BuildContext context,
    String title,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Header Bar Widget (Search & Profile Section)
  Widget _buildHeader(
    BuildContext context,
    DashboardKantinProvider provider,
    bool isDark,
    bool isDesktop,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    Color outlineVariantColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border(
          bottom: BorderSide(
            color: outlineVariantColor.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Drawer Trigger on Mobile
          if (!isDesktop) ...[
            Builder(
              builder: (innerContext) {
                return IconButton(
                  icon: Icon(Icons.menu_rounded, color: textColor),
                  onPressed: () => Scaffold.of(innerContext).openDrawer(),
                );
              },
            ),
            const SizedBox(width: 4),
          ],
          // Search Input (w-80 equivalent max-width 320)
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF0E223B) : const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF1E3A5F)
                      : const Color(0xFFD0E1FD),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: TextStyle(color: textColor, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Cari menu...',
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Theme Toggle Button
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.amber : Colors.indigo,
              size: 22,
            ),
            onPressed: () => provider.toggleTheme(),
          ),
          const SizedBox(width: 6),
          Container(
            height: 20,
            width: 1,
            color: outlineVariantColor.withOpacity(0.3),
          ),
          const SizedBox(width: 16),
          // User Profile Block
          Row(
            children: [
              if (isDesktop) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.username.isEmpty
                          ? 'Kantin Mitra'
                          : widget.username,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      'Pemilik Kantin',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: subTextColor.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
              ],
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF005F5A),
                      const Color(0xFF7DD6CE).withOpacity(0.8)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF005F5A).withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.username.isNotEmpty
                        ? widget.username[0].toUpperCase()
                        : 'K',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Welcome Banner Hero Section Widget
  Widget _buildWelcomeBanner(
    Color primaryColor,
    Color primaryContainer,
    Color onPrimaryContainer,
    Color secondaryContainer,
    Color onSecondaryContainer,
  ) {
    final media = MediaQuery.of(context);
    final isMobile = media.size.width < 768;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0B1C30),
            primaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Geometric decorative circles
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7DD6CE).withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          // Fastfood background icon (decorative)
          Positioned(
            right: 32,
            bottom: -10,
            top: -10,
            child: Opacity(
              opacity: 0.08,
              child: const Icon(
                Icons.restaurant_menu_rounded,
                size: 130,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isMobile ? 22.0 : 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mini Chip Tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7DD6CE).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: const Color(0xFF7DD6CE).withOpacity(0.25),
                        width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF7DD6CE),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'FOOD BYTE',
                        style: TextStyle(
                          color: Color(0xFF7DD6CE),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Kelola Kantin Anda Lebih Cepat',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isMobile ? 20 : 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: isMobile ? double.infinity : 480,
                  child: Text(
                    'Kelola pesanan masuk pelanggan, dan kelola menu makanan dengan lebih modern & efisien.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.75),
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7DD6CE),
                        foregroundColor: const Color(0xFF0B1C30),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PesananScreen(userId: widget.userId),
                          ),
                        );
                        if (mounted) {
                          context
                              .read<DashboardKantinProvider>()
                              .loadDashboardData(widget.userId);
                        }
                      },
                      icon: const Icon(Icons.remove_red_eye_sharp, size: 16),
                      label: const Text(
                        'Lihat Pesanan',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ============================================================================
  /// SISTEM PERINGATAN DINI (EARLY WARNING SYSTEM) PERSEDIAAN STOK
  /// ============================================================================
  Widget _buildStockEarlyWarningBanner(
    BuildContext context,
    DashboardKantinProvider provider,
    bool isDark,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final lowStockItems = provider.lowStockProducts;

    if (lowStockItems.isEmpty) {
      // Status Tenang: Semua Stok Aman
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F2922)
              : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF1B5E20).withOpacity(0.4)
                : const Color(0xFF81C784).withOpacity(0.5),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: Color(0xFF2E7D32),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Semua Persediaan Menu Aman',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Seluruh menu kantin saat ini memiliki stok di atas ambang batas minimum persediaan.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11.5,
                      color: isDark
                          ? Colors.white70
                          : const Color(0xFF2E7D32).withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Status Bahaya / Peringatan Dini: Stok Menipis atau Habis
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF331411), const Color(0xFF241010)]
              : [const Color(0xFFFFF3E0), const Color(0xFFFFEBEE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFBA1A1A).withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBA1A1A).withOpacity(isDark ? 0.2 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Peringatan Dini
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFBA1A1A).withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFBA1A1A).withOpacity(0.25),
                  ),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFBA1A1A),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'SISTEM PERINGATAN DINI STOK',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                            color: Color(0xFFBA1A1A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBA1A1A),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${lowStockItems.length} MENU KRITIS',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bahan baku berada di bawah ambang batas minimum. Lakukan pengadaan/restock segera!',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : const Color(0xFF4A100F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Daftar Kartu Menu Stok Menipis
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: lowStockItems.map((item) {
                final int stock = (item['stock'] as num?)?.toInt() ?? 0;
                final int minStock = (item['min_stock'] as num?)?.toInt() ?? 5;
                final bool isOut = stock <= 0;
                final String itemId = (item['id'] ?? '').toString();
                final String itemName = (item['name'] ?? '-').toString();
                final double ratio = minStock > 0 ? (stock / (minStock * 2)).clamp(0.0, 1.0) : 0.0;

                return Container(
                  width: 250,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E22) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isOut
                          ? const Color(0xFFBA1A1A).withOpacity(0.5)
                          : const Color(0xFFE65100).withOpacity(0.35),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 38,
                              height: 38,
                              color: Colors.grey.withOpacity(0.12),
                              child: (item['imageUrl'] != null && (item['imageUrl'] as String).isNotEmpty)
                                  ? Image.network(
                                      item['imageUrl'],
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.restaurant_menu_rounded,
                                        size: 20,
                                        color: Colors.grey,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.restaurant_menu_rounded,
                                      size: 20,
                                      color: Colors.grey,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  itemName,
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: isOut
                                        ? const Color(0xFFBA1A1A).withOpacity(0.12)
                                        : const Color(0xFFE65100).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isOut ? 'STOK HABIS (0)' : 'SISA $stock (MIN. $minStock)',
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: isOut ? const Color(0xFFBA1A1A) : const Color(0xFFE65100),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Progress Bar Indikator Stok
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 5,
                          backgroundColor: Colors.grey.withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isOut
                                ? const Color(0xFFBA1A1A)
                                : (stock <= (minStock / 2) ? const Color(0xFFE65100) : Colors.amber),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Tombol Restock Cepat
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showQuickRestockDialog(
                            context: context,
                            productId: itemId,
                            productName: itemName,
                            currentStock: stock,
                            minStock: minStock,
                            primaryColor: primaryColor,
                            isDark: isDark,
                          ),
                          icon: const Icon(Icons.bolt_rounded, size: 14),
                          label: const Text(
                            'Restock Cepat',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isOut ? const Color(0xFFBA1A1A) : const Color(0xFF005F5A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// DIALOG MODAL RESTOCK CEPAT DARI DASBOR
  void _showQuickRestockDialog({
    required BuildContext context,
    required String productId,
    required String productName,
    required int currentStock,
    required int minStock,
    required Color primaryColor,
    required bool isDark,
  }) {
    final provider = context.read<DashboardKantinProvider>();
    final controller = TextEditingController(text: '10');
    int selectedAmount = 10;
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            void setQuickAmount(int val) {
              setModalState(() {
                selectedAmount = val;
                controller.text = val.toString();
              });
            }

            Future<void> submit() async {
              final val = int.tryParse(controller.text.trim()) ?? 0;
              if (val <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan jumlah penambahan stok yang valid (> 0)'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              setModalState(() => isSubmitting = true);
              final ok = await provider.quickRestock(productId, val);
              if (!dialogCtx.mounted) return;
              Navigator.pop(dialogCtx);
              if (!mounted) return;

              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Berhasil menambah +$val porsi stok untuk "$productName"!'),
                    backgroundColor: const Color(0xFF005F5A),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal menambah stok. Silakan coba lagi.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return Dialog(
              backgroundColor: isDark ? const Color(0xFF1E1E22) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.bolt_rounded, color: primaryColor, size: 22),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Restock Cepat',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                productName,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : Colors.black54,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Info sisa stok saat ini
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Stok Saat Ini: $currentStock porsi',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                          Text(
                            'Batas Min: $minStock porsi',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      'Pilih Jumlah Penambahan (+Stok):',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Quick Chips (+5, +10, +20, +50, +100)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [5, 10, 20, 50, 100].map((numVal) {
                        final isSel = selectedAmount == numVal;
                        return InkWell(
                          onTap: () => setQuickAmount(numVal),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSel ? primaryColor : primaryColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSel ? primaryColor : primaryColor.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              '+$numVal',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isSel ? Colors.white : primaryColor,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Field Custom Input
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        setModalState(() {
                          selectedAmount = int.tryParse(val) ?? 0;
                        });
                      },
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Atau Masukkan Jumlah Manual',
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                        suffixText: 'porsi',
                        filled: true,
                        fillColor: primaryColor.withOpacity(0.04),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: primaryColor.withOpacity(0.25)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: primaryColor.withOpacity(0.25)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: primaryColor, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Footer Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    'Simpan Stok',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          },
        );
      },
    );
  }

  Widget _buildStatsGrid(
    DashboardKantinProvider provider,
    Color primaryColor,
    Color secondaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    // Ambil data statistik dari provider (backend)
    final int lowStockCount = provider.lowStockCount;
    final String stokMenipisText =
        lowStockCount > 0 ? "$lowStockCount Item" : "Tidak ada";
    final int successCount = provider.successOrderCount;
    final String pesananSuksesText =
        successCount > 0 ? "$successCount Pesanan" : "Tidak ada";
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final double spacing = 16.0;
        final double itemWidth = isMobile
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * 2)) / 3;
        final cards = [
          _buildStatsCard(
            icon: Icons.payments_rounded,
            iconBg: secondaryColor.withOpacity(0.1),
            iconColor: secondaryColor,
            label: 'Total Pendapatan',
            value: 'Rp ${_formatPrice(provider.totalRevenueToday)}',
            rightWidget: TextButton(
              onPressed: () async {
                final dashboardProvider =
                    context.read<DashboardKantinProvider>();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StatistikaScreen(userId: widget.userId),
                  ),
                );
                if (!mounted) return;
                dashboardProvider.loadDashboardData(widget.userId);
              },
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Statistika',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            cardColor: cardColor,
            borderColor: borderColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          _buildStatsCard(
            icon: Icons.task_alt_rounded,
            iconBg: primaryColor.withOpacity(0.1),
            iconColor: primaryColor,
            label: 'Total Pesanan Sukses',
            value: pesananSuksesText,
            rightWidget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Semua',
                style: TextStyle(
                  color: textColor.withOpacity(0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            cardColor: cardColor,
            borderColor: borderColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          _buildStatsCard(
            icon: Icons.warning_rounded,
            iconBg: Colors.red.withOpacity(0.1),
            iconColor: Colors.red,
            label: 'Stok Menipis',
            value: stokMenipisText,
            rightWidget: TextButton(
              onPressed: () async {
                final dashboardProvider =
                    context.read<DashboardKantinProvider>();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProdukScreen(userId: widget.userId)),
                );
                if (!mounted) return;
                dashboardProvider.loadDashboardData(widget.userId);
              },
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Detail',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            cardColor: cardColor,
            borderColor: borderColor,
            textColor: textColor,
            subTextColor: subTextColor,
          ),
        ];
        if (isMobile) {
          return Column(
            children: cards
                .map(
                  (card) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: card,
                  ),
                )
                .toList(),
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: cards
                .map((card) => SizedBox(width: itemWidth, child: card))
                .toList(),
          );
        }
      },
    );
  }

  /// Stats Card Single Component
  Widget _buildStatsCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    required Widget rightWidget,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return HoverableContainer(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row Icon and Right Action/Trend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                rightWidget,
              ],
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                color: subTextColor.withOpacity(0.7),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 2 Menu Buttons (Quick Action Grid)
  Widget _buildQuickActionGrid(
    Color primaryColor,
    Color secondaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final double width =
            isMobile ? constraints.maxWidth : (constraints.maxWidth - 16) / 2;
        final buttons = [
          _buildQuickActionButton(
            icon: Icons.restaurant_rounded,
            title: 'Produk',
            subtitle: 'Kelola menu & harga',
            activeColor: primaryColor,
            iconBg: cardColor,
            iconColor: primaryColor,
            cardBg: isDarkColor(cardColor)
                ? const Color(0xFF142A45)
                : const Color(0xFFDCE9FF).withOpacity(0.3),
            onTap: () async {
              final dashboardProvider = context.read<DashboardKantinProvider>();
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProdukScreen(userId: widget.userId)),
              );
              if (!mounted) return;
              dashboardProvider.loadDashboardData(widget.userId);
            },
            textColor: textColor,
          ),
          _buildQuickActionButton(
            icon: Icons.shopping_cart_rounded,
            title: 'Pesanan',
            subtitle: 'Antrian pelanggan',
            activeColor: secondaryColor,
            iconBg: cardColor,
            iconColor: secondaryColor,
            cardBg: isDarkColor(cardColor)
                ? const Color(0xFF1F2228)
                : const Color(0xFFFFF0E6).withOpacity(0.5),
            onTap: () async {
              final dashboardProvider = context.read<DashboardKantinProvider>();
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PesananScreen(userId: widget.userId),
                ),
              );
              if (!mounted) return;
              dashboardProvider.loadDashboardData(widget.userId);
            },
            textColor: textColor,
          ),
        ];
        if (isMobile) {
          return Column(
            children: [buttons[0], const SizedBox(height: 12), buttons[1]],
          );
        } else {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: width, child: buttons[0]),
              SizedBox(width: width, child: buttons[1]),
            ],
          );
        }
      },
    );
  }

  /// Helper to detect if a background color is dark
  bool isDarkColor(Color color) {
    return color.computeLuminance() < 0.2;
  }

  /// Quick Action Button component
  Widget _buildQuickActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color activeColor,
    required Color iconBg,
    required Color iconColor,
    required Color cardBg,
    required VoidCallback onTap,
    required Color textColor,
  }) {
    return HoverableContainer(
      child: Material(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11.5,
                          color: textColor.withOpacity(0.65),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: textColor.withOpacity(0.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Section Produk Terbaru
  Widget _buildProdukTerbaruGrid(
    DashboardKantinProvider provider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    // Saring produk berdasarkan filter pencarian di header secara real-time
    final List<Map<String, dynamic>> rawProducts = provider.latestProducts;
    final filteredProducts = rawProducts.where((p) {
      final name = p['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Produk Terbaru',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProdukScreen(userId: widget.userId)),
                );
                if (mounted) {
                  context
                      .read<DashboardKantinProvider>()
                      .loadDashboardData(widget.userId);
                }
              },
              child: Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (filteredProducts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: Text(
                'Tidak ada produk tersedia.',
                style: TextStyle(color: subTextColor),
              ),
            ),
          )
        else
          SizedBox(
            height: 310,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                children: filteredProducts.map((product) {
                  return Container(
                    width: 190,
                    margin: const EdgeInsets.only(right: 14),
                    child: _buildProductCard(
                      product,
                      primaryColor,
                      cardColor,
                      borderColor,
                      textColor,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  /// Kartu Produk Individu (Sesuai dengan web aslinya)
  Widget _buildProductCard(
    Map<String, dynamic> product,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    final int stock = product['stock'] ?? 0;
    final int minStock = product['min_stock'] ?? 5;
    final bool isOut = stock <= 0;
    final bool isLowStock = stock <= minStock;

    return HoverableContainer(
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOut
                ? const Color(0xFFBA1A1A).withOpacity(0.4)
                : (isLowStock ? const Color(0xFFE65100).withOpacity(0.35) : borderColor),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // AspectRatio Image Box dengan Badge Overlay
            AspectRatio(
              aspectRatio: 1.05,
              child: Stack(
                children: [
                  Image.network(
                    product['imageUrl'] ?? '',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.withOpacity(0.15),
                      child: const Center(
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          color: Colors.grey,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  // Overlay badge status stok peringatan dini
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isOut
                            ? const Color(0xFFFFDAD6)
                            : (isLowStock
                                ? const Color(0xFFFFE0B2)
                                : Colors.white.withOpacity(0.95)),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 3,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLowStock) ...[
                            Icon(
                              isOut ? Icons.cancel_rounded : Icons.warning_amber_rounded,
                              size: 11,
                              color: isOut ? const Color(0xFF93000A) : const Color(0xFFE65100),
                            ),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            isOut
                                ? 'Habis (0)'
                                : (isLowStock ? 'Menipis ($stock/$minStock)' : 'Stok: $stock'),
                            style: TextStyle(
                              color: isOut
                                  ? const Color(0xFF93000A)
                                  : (isLowStock ? const Color(0xFFE65100) : primaryColor),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Deskripsi produk bawah
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? '-',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: textColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Rp ${_formatPrice(product['price'] ?? 0)}',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: primaryColor,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Baris sisa stok & tombol restock cepat
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Min: $minStock porsi',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 10.5,
                            color: isLowStock ? const Color(0xFFE65100) : textColor.withOpacity(0.6),
                            fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => _showQuickRestockDialog(
                          context: context,
                          productId: (product['id'] ?? '').toString(),
                          productName: (product['name'] ?? '-').toString(),
                          currentStock: stock,
                          minStock: minStock,
                          primaryColor: primaryColor,
                          isDark: Theme.of(context).brightness == Brightness.dark,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: isLowStock
                                ? const Color(0xFFBA1A1A).withOpacity(0.1)
                                : primaryColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isLowStock
                                  ? const Color(0xFFBA1A1A).withOpacity(0.3)
                                  : primaryColor.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 12,
                                color: isLowStock ? const Color(0xFFBA1A1A) : primaryColor,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'Restock',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isLowStock ? const Color(0xFFBA1A1A) : primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section Riwayat Token (3 Kolom)
  Widget _buildRiwayatTokenGrid(
    DashboardKantinProvider provider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final List<Map<String, dynamic>> rawTokens = provider.myTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Riwayat Token',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _showAllTokens = !_showAllTokens;
                });
              },
              child: Text(
                _showAllTokens ? 'Sembunyikan' : 'Lihat Semua',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (rawTokens.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: Text(
                'Tidak ada riwayat token.',
                style: TextStyle(color: subTextColor),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              final int columns = isMobile ? 1 : 3;
              final double gap = 12.0;
              final double width =
                  (constraints.maxWidth - (gap * (columns - 1))) / columns;
              final displayCount = _showAllTokens
                  ? rawTokens.length
                  : (rawTokens.length > 3 ? 3 : rawTokens.length);
              final List<Widget> items = [];
              for (int i = 0; i < displayCount; i++) {
                final token = rawTokens[i];
                items.add(
                  SizedBox(
                    width: width,
                    child: _buildTokenCard(
                      token,
                      primaryColor,
                      cardColor,
                      borderColor,
                      textColor,
                      subTextColor,
                    ),
                  ),
                );
              }
              return Wrap(spacing: gap, runSpacing: gap, children: items);
            },
          ),
      ],
    );
  }

  /// Kartu Token Item (Sesuai Desain Asli Web HTML)
  Widget _buildTokenCard(
    Map<String, dynamic> token,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final String code =
        token['no_transaksi'] ?? token['transaction_number'] ?? '-';
    final String customerName = token['customer_name'] ?? '-';

    // Hitung status token
    final String statusStr =
        (token['status'] ?? token['order_status'] ?? token['status_text'] ?? '')
            .toString()
            .toLowerCase();
    Color statusBgColor;
    Color statusTextColor;
    String statusLabel;

    if (statusStr == 'paid' ||
        statusStr == 'selesai' ||
        statusStr == 'completed' ||
        statusStr == 'success' ||
        statusStr == '2' ||
        token['status'] == 2) {
      statusBgColor = const Color(0xFFE8F5E9); // Hijau muda
      statusTextColor = const Color(0xFF2E7D32); // Hijau tua
      statusLabel = 'Terbayar';
    } else if (statusStr == 'failed' ||
        statusStr == 'gagal' ||
        statusStr == '3' ||
        token['status'] == 3) {
      statusBgColor = const Color(0xFFFFEBEE); // Merah muda
      statusTextColor = const Color(0xFFC62828); // Merah tua
      statusLabel = 'Gagal';
    } else {
      statusBgColor = const Color(0xFFFFF3E0); // Orange muda
      statusTextColor = const Color(0xFFEF6C00); // Orange tua
      statusLabel = 'Pending';
    }

    return HoverableContainer(
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            final details = context
                .read<DashboardKantinProvider>()
                .getTokenDetailsForCanteen(token, widget.userId);
            final canteenItems = details['items'] as List<dynamic>;
            final int subtotalKantin = details['subtotal'] ?? 0;
            final formatter = NumberFormat.currency(
                locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

            showDialog(
              context: context,
              builder: (context) {
                return Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  backgroundColor: cardColor,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 380),
                    padding: const EdgeInsets.all(24),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Detail Token',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kode Token:',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                color: subTextColor,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: code));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Token $code disalin!'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    code,
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.copy_rounded,
                                      size: 12, color: primaryColor),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pelanggan:',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                color: subTextColor,
                              ),
                            ),
                            Text(
                              customerName,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Pesanan Anda:',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (canteenItems.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'Pesanan tidak memiliki detail menu spesifik. Nominal: ${formatter.format(subtotalKantin)}',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                color: subTextColor,
                              ),
                            ),
                          )
                        else
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: canteenItems.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, idx) {
                                final item = canteenItems[idx];
                                final itemName =
                                    item['product_name'] ?? item['name'] ?? '-';
                                final price = int.tryParse(
                                        (item['unit_price'] ??
                                                item['price'] ??
                                                0)
                                            .toString()) ??
                                    0;
                                final qty = int.tryParse(
                                        (item['quantity'] ?? item['qty'] ?? 1)
                                            .toString()) ??
                                    0;
                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$itemName x$qty',
                                        style: TextStyle(
                                          fontFamily: 'PlusJakartaSans',
                                          fontSize: 12.5,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatter.format(price * qty),
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Pendapatan Anda:',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            Text(
                              formatter.format(subtotalKantin),
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ),
                    ],
                  ),
                ),
              ),
                );
              },
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                // Token / Ticket Icon dengan primaryContainer bg
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.confirmation_number_rounded,
                    color: primaryColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        code,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        customerName,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: subTextColor.withOpacity(0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Status Chip / Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: statusTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Kanan Section: Panel Aktivitas Terkini (Responsive & Dinamis)
  Widget _buildRecentActivityFeed(
    DashboardKantinProvider provider,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final List<Map<String, dynamic>> rawActivities = provider.myTokens.map((e) {
      final code = e['no_transaksi'] ?? e['transaction_number'] ?? '-';
      final customer = e['customer_name'] ?? '-';
      final date = e['created_at']?.toString().split(' ').first ?? 'Hari ini';
      final isPaid = e['status']?.toString().toLowerCase() == 'paid';
      return {
        'title': isPaid ? 'Pesanan #$code Selesai' : 'Pesanan Baru #$code',
        'sub': 'Customer: $customer • $date',
        'icon':
            isPaid ? Icons.check_circle_rounded : Icons.shopping_bag_rounded,
        'iconColor': isPaid ? Colors.green : Colors.blue,
        'iconBg': isPaid
            ? isPaid
                ? Colors.green.withOpacity(0.1)
                : Colors.blue.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
      };
    }).toList();

    final displayCount = rawActivities.length > 5 ? 5 : rawActivities.length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Aktivitas Terkini',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          if (rawActivities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 40,
                      color: subTextColor.withOpacity(0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada aktivitas hari ini.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: subTextColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayCount,
              itemBuilder: (context, index) {
                final act = rawActivities[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 18.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: act['iconBg'],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          act['icon'],
                          color: act['iconColor'],
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              act['title'] ?? '',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: textColor,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              act['sub'] ?? '',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                color: subTextColor.withOpacity(0.7),
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 6),
          if (rawActivities.length > 5)
            TextButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RiwayatScreen(),
                  ),
                );
                if (mounted) {
                  context
                      .read<DashboardKantinProvider>()
                      .loadDashboardData(widget.userId);
                }
              },
              child: Text(
                'Lihat Semua Aktivitas',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Formatting Numeric Prices Helper
  String _formatPrice(int price) {
    final str = price.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count == 3 && i > 0) {
        buffer.write('.');
        count = 0;
      }
    }
    return buffer.toString().split('').reversed.join('');
  }
}

/// Painter kustom untuk melukis Dashed/Dotted Border bulat pada widget Tambah Menu
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;
  final double borderRadius;
  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 6.0,
    this.dashGap = 4.0,
    this.borderRadius = 16.0,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );
    final Path path = Path()..addRRect(rrect);
    final Path dashedPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashGap;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.borderRadius != borderRadius;
  }
}

/// Helper Widget untuk mengelola efek Mikro-Hover interaktif premium
class HoverableContainer extends StatefulWidget {
  final Widget child;
  const HoverableContainer({super.key, required this.child});
  @override
  State<HoverableContainer> createState() => _HoverableContainerState();
}

class _HoverableContainerState extends State<HoverableContainer> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        transform: _isHovered
            ? (Matrix4.identity()..translate(0, -3, 0))
            : Matrix4.identity(),
        child: widget.child,
      ),
    );
  }
}
