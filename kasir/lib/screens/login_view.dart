import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/login_view_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/reset_password_dialog.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoginViewModel>(
      create: (_) => LoginViewModel(),
      child: const AuthView(),
    );
  }
}

class AuthView extends StatelessWidget {
  const AuthView({super.key});

  // Dekorasi input dengan AppColors terpusat
  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 17),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      filled: true,
      fillColor: AppColors.surfaceLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: AppColors.pastelRed, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // TopNavBar (Kembali ke Beranda)
            Container(
              height: 56,
              width: double.infinity,
              color: const Color(0xFF041917), // Ultra Dark Deep Teal
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white70,
                      size: 14,
                    ),
                    label: const Text(
                      'Kembali ke Beranda',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.15), width: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main Content Layout Builder (Responsif)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 768) {
                    // Tampilan Desktop / Tablet (Berdampingan)
                    return Row(
                      children: [
                        Expanded(child: _buildLeftSidePresentation()),
                        Expanded(child: _buildRightSideForm(context, vm)),
                      ],
                    );
                  } else {
                    // Tampilan Smartphone (Menumpuk secara Vertikal)
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildLeftSidePresentation(),
                          _buildRightSideForm(context, vm),
                        ],
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sisi Kiri: Presentasi Brand (Warna Gelap Deep Teal yang Sangat Gelap)
  Widget _buildLeftSidePresentation() {
    return Container(
      color: const Color(
          0xFF041917), // Ultra Dark Deep Teal (Maksimum gelap & premium)
      padding: const EdgeInsets.all(48.0),
      constraints: const BoxConstraints(minHeight: 500),
      child: Center(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: 500,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/logo.png',
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Food Byte',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.28,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Kelola food court secara modern dengan token digital pembayaran dan sistem kasir terpusat.',
                  style: TextStyle(
                    color: AppColors.pastelMintLight, // mint-light
                    fontSize: 18,
                    height: 1.5,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 32),
                _buildFeatureItem(
                  Icons.dashboard_customize_outlined,
                  'Dashboard realtime',
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.storefront_outlined,
                  'Kelola banyak Kantin',
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.analytics_outlined,
                  'Monitoring transaksi',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 24), // brandAccent mint-teal
        const SizedBox(width: 17),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 17)),
      ],
    );
  }

  // Sisi Kanan: Form Pengisian Login & Registrasi
  Widget _buildRightSideForm(BuildContext context, LoginViewModel vm) {
    return Container(
      color: AppColors.background, // Match application light pastel background
      padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 32.0),
      child: Center(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: 360,
            child: Form(
            key: vm.formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  vm.isLogin ? 'Masuk Akun' : 'Daftar Akun',
                  style: const TextStyle(
                    color: AppColors.textPrimary, // on-surface slate navy
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: vm.isLogin ? TextAlign.center : TextAlign.left,
                ),
                const SizedBox(height: 8),
                Text(
                  vm.isLogin
                      ? 'Masukkan akun untuk melanjutkan.'
                      : 'Buat akun baru untuk Kantin Anda.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 17,
                  ),
                  textAlign: vm.isLogin ? TextAlign.center : TextAlign.left,
                ),
                const SizedBox(height: 32),

                // Lapisan Form Input Username
                TextFormField(
                  controller: vm.usernameController,
                  style: const TextStyle(fontSize: 17),
                  decoration: _inputDecoration(hintText: 'Username'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Username wajib diisi' : null,
                ),

                // Form Input Email (Hanya muncul saat Registrasi)
                if (!vm.isLogin) ...[
                  const SizedBox(height: 17),
                  TextFormField(
                    controller: vm.emailController,
                    style: const TextStyle(fontSize: 17),
                    keyboardType: TextInputType.emailAddress,
                    decoration: _inputDecoration(hintText: 'Email'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@')) return 'Email tidak valid';
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 17),

                // Lapisan Form Input Password
                TextFormField(
                  controller: vm.passwordController,
                  obscureText: vm.obscurePassword,
                  style: const TextStyle(fontSize: 17),
                  decoration: _inputDecoration(
                    hintText: 'Password',
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: IconButton(
                        onPressed: vm.toggleObscure,
                        icon: Icon(
                          vm.obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF5F5E60),
                        ),
                      ),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password wajib diisi';
                    if (v.length < 6) return 'Minimal 6 karakter';
                    return null;
                  },
                ),

                // Lupa Kata Sandi (Hanya muncul saat Login)
                if (vm.isLogin) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const ResetPasswordDialog(),
                        );
                      },
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Lupa kata sandi?',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],

                // Form Input Konfirmasi Password (Hanya muncul saat Registrasi)
                if (!vm.isLogin) ...[
                  const SizedBox(height: 17),
                  TextFormField(
                    controller: vm.confirmPasswordController,
                    obscureText: vm.obscureConfirmPassword,
                    style: const TextStyle(fontSize: 17),
                    decoration: _inputDecoration(
                      hintText: 'Konfirmasi Password',
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: IconButton(
                          onPressed: vm.toggleObscureConfirm,
                          icon: Icon(
                            vm.obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: const Color(0xFF5F5E60),
                          ),
                        ),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Konfirmasi password wajib diisi';
                      }
                      if (v != vm.passwordController.text) {
                        return 'Password tidak cocok';
                      }
                      return null;
                    },
                  ),
                ],

                // Notifikasi Baris Pesan Error Backend
                if (vm.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    vm.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 32),

                // Tombol Submit Utama (CTA)
                ElevatedButton(
                  onPressed: vm.loading ? null : () => vm.submit(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, // Deep Teal
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    vm.loading
                        ? (vm.isLogin ? 'Mencoba...' : 'Mendaftar...')
                        : (vm.isLogin ? 'Masuk' : 'Daftar'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Alih Halaman (Teks Bawah)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      vm.isLogin ? 'Belum punya akun? ' : 'Sudah punya akun? ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 17,
                      ),
                    ),
                    GestureDetector(
                      onTap: vm.toggleMode,
                      child: Text(
                        vm.isLogin ? 'Register' : 'Login',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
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
  }
}
