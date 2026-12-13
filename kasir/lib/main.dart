import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'viewmodels/dashboard_kantin_provider.dart';
import 'viewmodels/produk_provider.dart';
import 'viewmodels/statistika_provider.dart';
import 'screens/landing_page.dart';
import 'screens/dashboard_kantin.dart';
import 'screens/kasir_dashboard_screen.dart';
import 'services/api_service.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await ApiService.loadCustomBaseUrl();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardKantinProvider()),
        ChangeNotifierProvider(create: (_) => ProdukProvider()),
        ChangeNotifierProvider(create: (_) => StatistikaProvider()),
      ],
      child: const KasirApp(),
    ),
  );
}

class NoOverscrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, details) {
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class KasirApp extends StatelessWidget {
  const KasirApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<DashboardKantinProvider>().isDarkMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistem Kasir Token',
      theme: isDark ? AppColors.darkTheme() : AppColors.lightTheme(),
      scrollBehavior: NoOverscrollBehavior(),
      home: const SessionWrapper(),
    );
  }
}

class SessionWrapper extends StatelessWidget {
  const SessionWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (snapshot.hasData) {
          final prefs = snapshot.data!;
          final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

          if (isLoggedIn) {
            final userId = prefs.getInt('user_id') ?? 0;
            final username = prefs.getString('username') ?? '';
            final role = prefs.getString('role') ?? 'kasir';

            if (role.toLowerCase() == 'kantin' || role.toLowerCase() == 'umkm') {
              return DashboardKantin(userId: userId, username: username);
            } else {
              return KasirDashboardScreen(userId: userId, username: username);
            }
          }
        }

        return const LandingPage();
      },
    );
  }
}
