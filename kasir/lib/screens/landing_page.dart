import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import 'login_view.dart';
import '../theme/app_colors.dart';
import '../services/api_service.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const _HomePage();
  }
}

class _HomePage extends StatefulWidget {
  const _HomePage();
  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _workflowKey = GlobalKey();
  // Scroll Controller untuk tracking posisi scroll jika diperlukan
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showServerSettingsDialog() {
    final textController = TextEditingController(text: ApiService.baseUrl);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text(
            'Pengaturan Server IP',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masukkan alamat IP backend server Anda (misal: 192.168.1.100:3000 atau domain production).',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: textController,
                  decoration: InputDecoration(
                    labelText: 'URL Server / IP',
                    hintText: '192.168.1.100:3000',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                await ApiService.setCustomBaseUrl(textController.text);
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Server IP diatur ke: ${ApiService.baseUrl}'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              child: const Text(
                'Simpan',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;
    final bool isTablet = screenWidth >= 640 && screenWidth < 1024;
    // Palette Warna — dari AppColors terpusat (lib/theme/app_colors.dart)
    const Color brandPrimary = AppColors.primary;
    const Color brandAccent = AppColors.accent;
    const Color brandSecondary = AppColors.peach;
    const Color textDark = AppColors.textPrimary;
    const Color textLight = AppColors.textSecondary;
    const Color bgLight = AppColors.background;
    const Color sectionBg = AppColors.surfaceLow;
    return Scaffold(
      backgroundColor: bgLight,
      // Drawer responsif untuk seluler
      drawer: !isDesktop
          ? Drawer(
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Food Byte",
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: brandPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      _buildDrawerLink("Fitur", () {
                        Navigator.pop(context);
                        _scrollToSection(_featuresKey);
                      }),
                      _buildDrawerLink("Cara Kerja", () {
                        Navigator.pop(context);
                        _scrollToSection(_workflowKey);
                      }),
                      _buildDrawerLink("Tentang Kami", () {
                        Navigator.pop(context);
                        _scrollToSection(_aboutKey);
                      }),
                      _buildDrawerLink("Pengaturan Server IP", () {
                        Navigator.pop(context);
                        _showServerSettingsDialog();
                      }),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AuthScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Login/Register",
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          // ─── BACKGROUND DECORATIVE GLOWS ───
          Positioned(
            top: -200,
            right: -100,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandAccent.withOpacity(0.12),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Positioned(
            top: 600,
            left: -200,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD3E4FE).withOpacity(0.18),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          // ─── MAIN CONTENT ───
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Ruang kosong untuk mengimbangi Navbar tetap (fixed)
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
              // HERO SECTION
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 60 : (isTablet ? 32 : 24),
                    vertical: isDesktop ? 80 : 40,
                  ),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 60,
                        runSpacing: 40,
                        children: [
                          // Kolom Teks Hero
                          SizedBox(
                            width: isDesktop ? 550 : double.infinity,
                            child: Column(
                              crossAxisAlignment: isDesktop
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                              children: [
                                // Badge Chip Rilis
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ).animate().fadeIn(duration: 600.ms).slideY(
                                      begin: -0.2,
                                      end: 0,
                                      curve: Curves.easeOutQuad,
                                    ),
                                const SizedBox(height: 24),

                                // Judul Utama dengan Gradasi
                                Text.rich(
                                  TextSpan(
                                    text: "Digitalkan Kantin Anda dengan ",
                                    children: [
                                      TextSpan(
                                        text: "Food Byte",
                                        style: TextStyle(
                                          foreground: Paint()
                                            ..shader = const LinearGradient(
                                              colors: [
                                                brandPrimary,
                                                Color(0xFF0D7A74),
                                              ],
                                            ).createShader(
                                              const Rect.fromLTWH(
                                                0.0,
                                                0.0,
                                                300.0,
                                                70.0,
                                              ),
                                            ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: isDesktop
                                      ? TextAlign.left
                                      : TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize:
                                        isDesktop ? 52 : (isTablet ? 42 : 32),
                                    fontWeight: FontWeight.w900,
                                    color: textDark,
                                    height: 1.15,
                                    letterSpacing: -1,
                                  ),
                                )
                                    .animate()
                                    .fadeIn(delay: 150.ms, duration: 600.ms)
                                    .slideY(begin: 0.1, end: 0),
                                const SizedBox(height: 20),

                                // Deskripsi
                                Text(
                                  "Sistem manajemen kantin modern terintegrasi dengan token digital, pengelolaan kasir terpusat, dan laporan analitik real-time.",
                                  textAlign: isDesktop
                                      ? TextAlign.left
                                      : TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: isDesktop ? 18 : 15,
                                    color: textLight,
                                    height: 1.6,
                                  ),
                                )
                                    .animate()
                                    .fadeIn(delay: 300.ms, duration: 600.ms)
                                    .slideY(begin: 0.1, end: 0),
                                const SizedBox(height: 36),

                                // Tombol Aksi
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 16,
                                  runSpacing: 16,
                                  children: [
                                    _InteractiveButton(
                                      text: "Mulai Sekarang",
                                      icon: Icons.arrow_forward_rounded,
                                      isPrimary: true,
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const AuthScreen(),
                                        ),
                                      ),
                                    ),
                                    _InteractiveButton(
                                      text: "Pelajari Fitur",
                                      icon: Icons.keyboard_arrow_down_rounded,
                                      isPrimary: false,
                                      onPressed: () =>
                                          _scrollToSection(_featuresKey),
                                    ),
                                  ],
                                )
                                    .animate()
                                    .fadeIn(delay: 450.ms, duration: 600.ms)
                                    .scale(begin: const Offset(0.95, 0.95)),
                              ],
                            ),
                          ),
                          // Kolom Visual Mockup Stack (Melayang)
                          SizedBox(
                            width: isDesktop
                                ? 480
                                : (isTablet ? 450 : double.infinity),
                            height: 380,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Gambar Utama dengan Glass Frame & Shadow
                                Positioned(
                                  top: 30,
                                  child: Container(
                                    width: isDesktop ? 420 : 360,
                                    height: 280,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        32,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: brandPrimary.withOpacity(
                                            0.15,
                                          ),
                                          blurRadius: 40,
                                          offset: const Offset(0, 20),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        32,
                                      ),
                                      child: Stack(
                                        children: [
                                          Image.asset(
                                            "assets/landing_page.png",
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                          // Overlay Gradasi
                                          Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withOpacity(
                                                    0.3,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                    .animate()
                                    .fadeIn(delay: 500.ms, duration: 800.ms)
                                    .scale(begin: const Offset(0.9, 0.9)),
                                // Floating Widget 1: Status Transaksi Sukses
                                Positioned(
                                  top: 10,
                                  left: 0,
                                  child: _buildFloatingBadge(
                                    icon: Icons.check_circle_rounded,
                                    iconColor: const Color(0xFF10B981),
                                    title: "Token Verifikasi",
                                    subtitle: "Transaksi #TK-2041 Sukses!",
                                  )
                                      .animate(
                                        onPlay: (controller) =>
                                            controller.repeat(reverse: true),
                                      )
                                      .moveY(
                                        begin: 0,
                                        end: -12,
                                        duration: 2500.ms,
                                        curve: Curves.easeInOutSine,
                                      ),
                                ),
                                // Floating Widget 2: Chart Pendapatan Mini
                                Positioned(
                                  bottom: 10,
                                  right: 0,
                                  child: _buildFloatingChartBadge(
                                    title: "Laporan Omzet",
                                    value: "Rp 2,4 jt",
                                    trend: "+15.8% hari ini",
                                  )
                                      .animate(
                                        onPlay: (controller) =>
                                            controller.repeat(reverse: true),
                                      )
                                      .moveY(
                                        begin: 0,
                                        end: 12,
                                        duration: 3000.ms,
                                        curve: Curves.easeInOutSine,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // FEATURES SECTION
              SliverToBoxAdapter(
                child: Container(
                  key: _featuresKey,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 60 : 24,
                    vertical: 90,
                  ),
                  color: sectionBg,
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          // Judul Section
                          Text(
                            "Fitur Unggulan",
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: isDesktop ? 38 : 30,
                              fontWeight: FontWeight.w900,
                              color: textDark,
                              letterSpacing: -0.5,
                            ),
                          ).animate().fadeIn().slideY(begin: 0.2),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 900,
                            child: Text(
                              "Food Byte menghadirkan ekosistem canggih untuk mengubah sistem kantin konvensional menjadi digital.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: isDesktop ? 16 : 14,
                                color: textLight,
                                height: 1.5,
                              ),
                            ),
                          ).animate().fadeIn(delay: 150.ms),
                          const SizedBox(height: 60),
                          // Grid Kartu Fitur (Responsif)
                          Wrap(
                            spacing: 24,
                            runSpacing: 24,
                            alignment: WrapAlignment.center,
                            children: [
                              HoverFeatureCard(
                                icon: Icons.qr_code,
                                title: "Token Digital",
                                desc:
                                    "Setiap pesanan dikonversi menjadi token unik yang terverifikasi dalam satu detik.",
                                colorTheme: Colors.blue.shade600,
                              ),
                              HoverFeatureCard(
                                icon: Icons.point_of_sale,
                                title: "Kasir Terpusat",
                                desc:
                                    "Kelola beberapa stan makanan dari satu dasbor tunggal yang mudah digunakan.",
                                colorTheme: brandPrimary,
                              ),
                              HoverFeatureCard(
                                icon: Icons.analytics,
                                title: "Analitik Real-time",
                                desc:
                                    "Pantau omzet harian, dan tren antrean secara instan.",
                                colorTheme: Colors.amber.shade700,
                              ),
                            ],
                          ).animate().fadeIn(delay: 300.ms),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // WORKFLOW / CARA KERJA SECTION
              SliverToBoxAdapter(
                child: Container(
                  key: _workflowKey,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 60 : 24,
                    vertical: 90,
                  ),
                  color: Colors.white,
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          // Judul Section
                          Text(
                            "Cara Kerja Food Byte",
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: isDesktop ? 38 : 30,
                              fontWeight: FontWeight.w900,
                              color: textDark,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const SizedBox(
                            width: 600,
                            child: Text(
                              "Hanya butuh 3 langkah instan untuk memesan hidangan secara modern.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 15,
                                color: textLight,
                                height: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 60),
                          // Langkah Alur
                          Wrap(
                            spacing: 30,
                            runSpacing: 40,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildWorkflowStep(
                                number: "01",
                                icon: Icons.phone_android_rounded,
                                title: "Pilih Menu & Pesan",
                                desc:
                                    "Pelanggan melihat daftar menu dan memesan langsung.",
                              ),
                              _buildWorkflowStep(
                                number: "02",
                                icon: Icons.qr_code_rounded,
                                title: "Dapatkan Token",
                                desc:
                                    "Pesanan dikonfirmasi dan pelanggan mendapatkan token secara otomatis.",
                              ),
                              _buildWorkflowStep(
                                number: "03",
                                icon: Icons.fastfood_rounded,
                                title: "Bayar & Ambil Makanan",
                                desc:
                                    "Tunjukkan token untuk membayar dan makanan siap saji.",
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // ABOUT SECTION
              SliverToBoxAdapter(
                child: Container(
                  key: _aboutKey,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 60 : 24,
                    vertical: 95,
                  ),
                  color: sectionBg,
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          Text(
                            "Tentang Kami",
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: isDesktop ? 38 : 30,
                              fontWeight: FontWeight.w900,
                              color: textDark,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 40),

                          // Struktur Split Responsif
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 60,
                            runSpacing: 40,
                            children: [
                              // Visual Ornamen (Kiri)
                              SizedBox(
                                width: isDesktop ? 480 : double.infinity,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      height: 260,
                                      width: isDesktop ? 440 : double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(24),
                                        gradient: const LinearGradient(
                                          colors: [
                                            brandPrimary,
                                            Color(0xFF0D7A74),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.rocket_launch_rounded,
                                          size: 70,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    // Kartu statistik penunjang visual
                                    Positioned(
                                      bottom: -20,
                                      right: 20,
                                      child: Card(
                                        elevation: 10,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.trending_up,
                                                color: brandSecondary,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                "Efisiensi Waktu",
                                                style: TextStyle(
                                                  fontFamily: 'PlusJakartaSans',
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.grey.shade800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Teks & Misi (Kanan)
                              SizedBox(
                                width: isDesktop ? 550 : double.infinity,
                                child: Column(
                                  crossAxisAlignment: isDesktop
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.center,
                                  children: [
                                    // Kutipan Visi
                                    Container(
                                      padding: const EdgeInsets.all(28),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.02,
                                            ),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.format_quote_rounded,
                                            size: 48,
                                            color: brandAccent,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            "Food Byte adalah solusi digital kelas satu untuk modernisasi total ekosistem kantin. Kami berdedikasi sepenuhnya untuk melahirkan pengalaman transaksi yang jauh lebih cepat dan transparan.",
                                            style: TextStyle(
                                              fontFamily: 'PlusJakartaSans',
                                              fontSize: isDesktop ? 17 : 15,
                                              fontWeight: FontWeight.w500,
                                              color: textDark,
                                              height: 1.7,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      "Dengan menggabungkan inovasi teknologi token digital dan dashboard analitik kasir terpusat, kami memberdayakan pemilik stan makanan serta pihak institusi untuk bersama-sama mengoptimalkan omzet harian sekaligus memberikan kemudahan terbaik bagi para konsumen.",
                                      textAlign: isDesktop
                                          ? TextAlign.left
                                          : TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 14,
                                        color: textLight,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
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
              // PREMIUM FOOTER
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 80,
                  ),
                  color: const Color(0xFF081423), // Dark Midnight Navy
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 60,
                            runSpacing: 40,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              // Info Kantin Hub
                              SizedBox(
                                width: 340,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Food Byte",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: brandAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Pelopor digitalisasi ekosistem food court modern di Indonesia.",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 14,
                                        color: Colors.grey.shade400,
                                        height: 1.6,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    // Ikon Media Sosial
                                    Row(
                                      children: [
                                        _buildSocialIcon(
                                          Icons.facebook_rounded,
                                        ),
                                        _buildSocialIcon(
                                          Icons.camera_alt_outlined,
                                        ),
                                        _buildSocialIcon(
                                          Icons.alternate_email_rounded,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Tautan Halaman
                              SizedBox(
                                width: 200,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Navigasi",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _buildFooterLink(
                                      "Fitur Utama",
                                      () => _scrollToSection(_featuresKey),
                                    ),
                                    _buildFooterLink(
                                      "Alur Sistem",
                                      () => _scrollToSection(_workflowKey),
                                    ),
                                    _buildFooterLink(
                                      "Tentang Kami",
                                      () => _scrollToSection(_aboutKey),
                                    ),
                                    _buildFooterLink(
                                      "Kebijakan Privasi",
                                      () {},
                                    ),
                                  ],
                                ),
                              ),
                              // Newsletter
                              SizedBox(
                                width: 320,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Langganan Berita",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "Dapatkan tips optimalisasi kantin dan update sistem teranyar.",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 13,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    // Kolom Langganan
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: "Email Anda",
                                              hintStyle: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 13,
                                              ),
                                              filled: true,
                                              fillColor: Colors.white
                                                  .withOpacity(0.06),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 14,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: brandPrimary,
                                            padding: const EdgeInsets.all(14),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          onPressed: () {},
                                          child: const Icon(
                                            Icons.send,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 60),
                          Divider(color: Colors.white.withOpacity(0.08)),
                          const SizedBox(height: 24),
                          Center(
                            child: Text(
                              "© 2026 Food Byte. All rights reserved.",
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // ─── FLOATING GLASSMORPHIC NAVBAR ───
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SafeArea(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.6),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Branding Logo
                            GestureDetector(
                              onTap: () {
                                _scrollController.animateTo(
                                  0.0,
                                  duration: const Duration(milliseconds: 800),
                                  curve: Curves.easeInOutCubic,
                                );
                              },
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      'assets/logo.png',
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    "Food Byte",
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: brandPrimary,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Menu Desktop
                            if (isDesktop)
                              Row(
                                children: [
                                  _InteractiveNavbarLink(
                                    title: "Fitur",
                                    onTap: () => _scrollToSection(_featuresKey),
                                  ),
                                  _InteractiveNavbarLink(
                                    title: "Cara Kerja",
                                    onTap: () => _scrollToSection(_workflowKey),
                                  ),
                                  _InteractiveNavbarLink(
                                    title: "Tentang Kami",
                                    onTap: () => _scrollToSection(_aboutKey),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: brandPrimary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const AuthScreen(),
                                      ),
                                    ),
                                    child: const Text(
                                      "Login/Register",
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ).animate().scale(delay: 200.ms),
                                ],
                              )
                            else
                              Row(
                                children: [
                                  Builder(
                                    builder: (innerContext) {
                                      return IconButton(
                                        onPressed: () {
                                          Scaffold.of(innerContext)
                                              .openDrawer();
                                        },
                                        icon: const Icon(
                                          Icons.menu_rounded,
                                          color: textDark,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget: Tautan Kategori di Drawer Seluler
  Widget _buildDrawerLink(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B1C30),
            ),
          ),
        ),
      ),
    );
  }

  // Helper Widget: Langkah Alur Workflow
  Widget _buildWorkflowStep({
    required String number,
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF005F5A), size: 24),
              ),
              Text(
                number,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey.shade300,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B1C30),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              color: Color(0xFF3E4948),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget: Tautan Menu Footer
  Widget _buildFooterLink(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            color: Colors.grey.shade400,
          ),
        ),
      ),
    );
  }

  // Helper Widget: Ikon Media Sosial Footer
  Widget _buildSocialIcon(IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  // Helper Widget: Floating Badge status sukses
  Widget _buildFloatingBadge({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper Widget: Floating Badge chart omzet
  Widget _buildFloatingChartBadge({
    required String title,
    required String value,
    required String trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF005F5A),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  trend,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── NAVBAR LINK INTERACTIVE (Desktop Hover) ───
class _InteractiveNavbarLink extends StatefulWidget {
  final String title;
  final VoidCallback onTap;
  const _InteractiveNavbarLink({required this.title, required this.onTap});
  @override
  State<_InteractiveNavbarLink> createState() => _InteractiveNavbarLinkState();
}

class _InteractiveNavbarLinkState extends State<_InteractiveNavbarLink> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedScale(
            scale: _isHovered ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _isHovered
                      ? const Color(0xFF005F5A)
                      : const Color(0xFF3E4948),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── CTA BUTTON INTERACTIVE (Hover Pulse/Scale) ───
class _InteractiveButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onPressed;
  const _InteractiveButton({
    required this.text,
    required this.icon,
    required this.isPrimary,
    required this.onPressed,
  });
  @override
  State<_InteractiveButton> createState() => _InteractiveButtonState();
}

class _InteractiveButtonState extends State<_InteractiveButton> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    final Color brandPrimary = const Color(0xFF005F5A);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.isPrimary ? brandPrimary : Colors.white,
            foregroundColor: widget.isPrimary ? Colors.white : brandPrimary,
            elevation: _isHovered ? 8 : 1,
            shadowColor: brandPrimary.withOpacity(0.2),
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: widget.isPrimary
                    ? Colors.transparent
                    : brandPrimary.withOpacity(0.4),
                width: 1.5,
              ),
            ),
          ),
          onPressed: widget.onPressed,
          icon: Text(
            widget.text,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              color: widget.isPrimary ? Colors.white : brandPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          label: Icon(
            widget.icon,
            color: widget.isPrimary ? Colors.white : brandPrimary,
            size: 18,
          ),
        ),
      ),
    );
  }
}

// ─── HOVER FEATURE CARD (Premium Redesigned) ───
class HoverFeatureCard extends StatefulWidget {
  final IconData icon;
  final String title, desc;
  final Color colorTheme;
  const HoverFeatureCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.colorTheme,
    super.key,
  });
  @override
  State<HoverFeatureCard> createState() => _HoverFeatureCardState();
}

class _HoverFeatureCardState extends State<HoverFeatureCard> {
  bool isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedScale(
        scale: isHovered ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isHovered
                  ? widget.colorTheme.withOpacity(0.3)
                  : Colors.grey.shade100,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: isHovered ? 30 : 15,
                color: isHovered
                    ? widget.colorTheme.withOpacity(0.12)
                    : Colors.black.withOpacity(0.02),
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Multi-layered visual icon wrapper (extremely premium SaaS feel)
              SizedBox(
                width: 60,
                height: 60,
                child: Stack(
                  children: [
                    // Background glowing aura
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isHovered
                            ? widget.colorTheme.withOpacity(0.2)
                            : widget.colorTheme.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    // Rotating decorative square
                    Positioned(
                      top: 6,
                      left: 6,
                      child: AnimatedRotation(
                        turns:
                            isHovered ? 0.125 : 0.0, // Rotates 45 deg on hover
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: widget.colorTheme.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    // Main Icon Container
                    Positioned(
                      top: 6,
                      left: 6,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isHovered
                                ? [
                                    widget.colorTheme,
                                    widget.colorTheme.withOpacity(0.8)
                                  ]
                                : [Colors.white, Colors.white],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isHovered
                                ? Colors.transparent
                                : widget.colorTheme.withOpacity(0.2),
                            width: 1.5,
                          ),
                          boxShadow: isHovered
                              ? [
                                  BoxShadow(
                                    color: widget.colorTheme.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  )
                                ]
                              : [],
                        ),
                        child: Icon(
                          widget.icon,
                          size: 22,
                          color: isHovered ? Colors.white : widget.colorTheme,
                        ),
                      ),
                    ),
                    // Small accent dot
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF8847), // Amber/Orange accent dot
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1C30),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.desc,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: Color(0xFF3E4948),
                  fontSize: 13.5,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
