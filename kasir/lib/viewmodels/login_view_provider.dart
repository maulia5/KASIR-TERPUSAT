import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../screens/dashboard_kantin.dart';
import '../screens/kasir_dashboard_screen.dart';

class LoginViewModel extends ChangeNotifier {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String role = 'kantin';
  bool isLogin = true;
  bool loading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  String? errorMessage;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void toggleMode() {
    isLogin = !isLogin;
    // Reset controllers on toggle
    confirmPasswordController.clear();
    errorMessage = null;
    notifyListeners();
  }

  void toggleObscure() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void toggleObscureConfirm() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  void setRole(String next) {
    role = next;
    notifyListeners();
  }

  Future<void> submit(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;

    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      if (isLogin) {
        final result = await ApiService.login(
          username: usernameController.text.trim(),
          password: passwordController.text,
        );

        final user =
            (result['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
        final userId = int.tryParse(user['id']?.toString() ?? '') ?? 0;
        final userRole = user['role']?.toString() ?? role;
        final realUsername =
            user['username']?.toString() ?? usernameController.text.trim();

        // Simpan sesi ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setInt('user_id', userId);
        await prefs.setString('username', realUsername);
        await prefs.setString('role', userRole);

        if (!context.mounted) return;

        if (userRole.toLowerCase() == 'kantin' ||
            userRole.toLowerCase() == 'umkm') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DashboardKantin(userId: userId, username: realUsername),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  KasirDashboardScreen(userId: userId, username: realUsername),
            ),
          );
        }
      } else {
        await ApiService.register(
          username: usernameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
          role: role,
        );

        if (!context.mounted) return;

        isLogin = true;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Registrasi berhasil')));
      }
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
