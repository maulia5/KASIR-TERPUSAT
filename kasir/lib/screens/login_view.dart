import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/login_view_provider.dart';
import '../theme/app_colors.dart';
import '../services/api_service.dart';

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
                          builder: (context) {
                            final resetUsernameController =
                                TextEditingController();
                            final resetPasswordController =
                                TextEditingController();
                            final resetConfirmPasswordController =
                                TextEditingController();
                            final resetFormKey = GlobalKey<FormState>();
                            bool loading = false;
                            String? errorText;
                            bool obscureResetPassword = true;
                            bool obscureConfirmResetPassword = true;
                            bool success = false;

                            return Dialog(
                              backgroundColor: Colors.transparent,
                              child: StatefulBuilder(
                                builder: (context, setDialogState) {
                                  InputDecoration dialogInputDecoration({
                                    required String hintText,
                                    Widget? suffixIcon,
                                  }) {
                                    return InputDecoration(
                                      hintText: hintText,
                                      hintStyle: const TextStyle(
                                          color: AppColors.textTertiary,
                                          fontSize: 14),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 11),
                                      filled: true,
                                      fillColor: AppColors.surfaceLow,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppColors.divider),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppColors.divider),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppColors.primary,
                                            width: 1.5),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppColors.pastelRed,
                                            width: 1),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                            color: AppColors.error, width: 1.5),
                                      ),
                                      suffixIcon: suffixIcon,
                                    );
                                  }

                                  return Container(
                                    constraints:
                                        const BoxConstraints(maxWidth: 340),
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: AppColors.divider,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      physics: const ClampingScrollPhysics(),
                                      child: success
                                          ? Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: AppColors.accent
                                                      .withOpacity(0.08),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.check_circle_rounded,
                                                  color: AppColors.accent,
                                                  size: 40,
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              const Text(
                                                'Sandi Diperbarui!',
                                                style: TextStyle(
                                                  fontFamily: 'PlusJakartaSans',
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 8),
                                              const Text(
                                                'Kata sandi Anda telah berhasil diperbarui. Silakan masuk kembali menggunakan kata sandi baru Anda.',
                                                style: TextStyle(
                                                  fontFamily: 'PlusJakartaSans',
                                                  fontSize: 12.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                  height: 1.4,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 20),
                                              SizedBox(
                                                width: double.infinity,
                                                child: ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.primary,
                                                    foregroundColor:
                                                        Colors.white,
                                                    elevation: 0,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                    ),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 12),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: const Text(
                                                    'Selesai',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'PlusJakartaSans',
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Form(
                                            key: resetFormKey,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.primary
                                                            .withOpacity(0.08),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      child: const Icon(
                                                        Icons
                                                            .lock_reset_rounded,
                                                        color:
                                                            AppColors.primary,
                                                        size: 22,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    const Text(
                                                      'Ganti Kata Sandi',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'PlusJakartaSans',
                                                        fontSize: 17,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 12),
                                                const Text(
                                                  'Masukkan username Anda untuk memperbarui kata sandi secara mandiri dan aman.',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'PlusJakartaSans',
                                                    fontSize: 12.5,
                                                    color:
                                                        AppColors.textSecondary,
                                                    height: 1.4,
                                                  ),
                                                ),
                                                const SizedBox(height: 16),

                                                // Input Username
                                                TextFormField(
                                                  controller:
                                                      resetUsernameController,
                                                  style: const TextStyle(
                                                      fontSize: 14.5),
                                                  decoration:
                                                      dialogInputDecoration(
                                                          hintText:
                                                              'Username Anda'),
                                                  validator: (v) => (v ==
                                                              null ||
                                                          v.isEmpty)
                                                      ? 'Username wajib diisi'
                                                      : null,
                                                ),
                                                const SizedBox(height: 10),

                                                // Input Password Baru
                                                TextFormField(
                                                  controller:
                                                      resetPasswordController,
                                                  obscureText:
                                                      obscureResetPassword,
                                                  style: const TextStyle(
                                                      fontSize: 14.5),
                                                  decoration:
                                                      dialogInputDecoration(
                                                    hintText: 'Kata Sandi Baru',
                                                    suffixIcon: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 4.0),
                                                      child: IconButton(
                                                        onPressed: () {
                                                          setDialogState(() {
                                                            obscureResetPassword =
                                                                !obscureResetPassword;
                                                          });
                                                        },
                                                        icon: Icon(
                                                          obscureResetPassword
                                                              ? Icons
                                                                  .visibility_off
                                                              : Icons
                                                                  .visibility,
                                                          color: const Color(
                                                              0xFF5F5E60),
                                                          size: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  validator: (v) {
                                                    if (v == null || v.isEmpty)
                                                      return 'Kata sandi baru wajib diisi';
                                                    if (v.length < 6)
                                                      return 'Minimal 6 karakter';
                                                    return null;
                                                  },
                                                ),
                                                const SizedBox(height: 10),

                                                // Input Konfirmasi Password Baru
                                                TextFormField(
                                                  controller:
                                                      resetConfirmPasswordController,
                                                  obscureText:
                                                      obscureConfirmResetPassword,
                                                  style: const TextStyle(
                                                      fontSize: 14.5),
                                                  decoration:
                                                      dialogInputDecoration(
                                                    hintText:
                                                        'Konfirmasi Kata Sandi Baru',
                                                    suffixIcon: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              right: 4.0),
                                                      child: IconButton(
                                                        onPressed: () {
                                                          setDialogState(() {
                                                            obscureConfirmResetPassword =
                                                                !obscureConfirmResetPassword;
                                                          });
                                                        },
                                                        icon: Icon(
                                                          obscureConfirmResetPassword
                                                              ? Icons
                                                                  .visibility_off
                                                              : Icons
                                                                  .visibility,
                                                          color: const Color(
                                                              0xFF5F5E60),
                                                          size: 20,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  validator: (v) {
                                                    if (v == null || v.isEmpty)
                                                      return 'Konfirmasi kata sandi wajib diisi';
                                                    if (v !=
                                                        resetPasswordController
                                                            .text)
                                                      return 'Kata sandi tidak cocok';
                                                    return null;
                                                  },
                                                ),

                                                if (errorText != null) ...[
                                                  const SizedBox(height: 10),
                                                  Text(
                                                    errorText!,
                                                    style: const TextStyle(
                                                      fontFamily:
                                                          'PlusJakartaSans',
                                                      color: Colors.red,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],

                                                const SizedBox(height: 18),

                                                // Tombol Aksi
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: OutlinedButton(
                                                        style: OutlinedButton
                                                            .styleFrom(
                                                          side: const BorderSide(
                                                              color: AppColors
                                                                  .divider),
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 12),
                                                        ),
                                                        onPressed: loading
                                                            ? null
                                                            : () =>
                                                                Navigator.pop(
                                                                    context),
                                                        child: const Text(
                                                          'Batal',
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'PlusJakartaSans',
                                                            color: AppColors
                                                                .textSecondary,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13.5,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                          backgroundColor:
                                                              AppColors.primary,
                                                          foregroundColor:
                                                              Colors.white,
                                                          elevation: 0,
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 12),
                                                        ),
                                                        onPressed: loading
                                                            ? null
                                                            : () async {
                                                                if (!resetFormKey
                                                                    .currentState!
                                                                    .validate())
                                                                  return;
                                                                setDialogState(
                                                                    () {
                                                                  loading =
                                                                      true;
                                                                  errorText =
                                                                      null;
                                                                });

                                                                try {
                                                                  await ApiService
                                                                      .resetPassword(
                                                                    username:
                                                                        resetUsernameController
                                                                            .text
                                                                            .trim(),
                                                                    password:
                                                                        resetPasswordController
                                                                            .text,
                                                                  );
                                                                  setDialogState(
                                                                      () {
                                                                    success =
                                                                        true;
                                                                  });
                                                                } catch (e) {
                                                                  setDialogState(
                                                                      () {
                                                                    errorText = e
                                                                        .toString()
                                                                        .replaceFirst(
                                                                            'Exception: ',
                                                                            '');
                                                                  });
                                                                } finally {
                                                                  setDialogState(
                                                                      () {
                                                                    loading =
                                                                        false;
                                                                  });
                                                                }
                                                              },
                                                        child: loading
                                                            ? const SizedBox(
                                                                width: 16,
                                                                height: 16,
                                                                child:
                                                                    CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2,
                                                                  valueColor: AlwaysStoppedAnimation<
                                                                          Color>(
                                                                      Colors
                                                                          .white),
                                                                ),
                                                              )
                                                            : const Text(
                                                                'Simpan',
                                                                style:
                                                                    TextStyle(
                                                                  fontFamily:
                                                                      'PlusJakartaSans',
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize:
                                                                      13.5,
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
                                  );
                                },
                              ),
                            );
                          },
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
