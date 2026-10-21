// ignore_for_file: unused_element, unused_field
import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kasir_models.dart';
import '../viewmodels/kasir_dashboard_provider.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import 'login_view.dart';

class KasirDashboardScreen extends StatelessWidget {
  final int userId;
  final String username;
  const KasirDashboardScreen({
    super.key,
    required this.userId,
    required this.username,
  });
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => KasirDashboardProvider(),
      child: _KasirDashboardView(userId: userId, username: username),
    );
  }
}

class _KasirDashboardView extends StatefulWidget {
  final int userId;
  final String username;
  const _KasirDashboardView({required this.userId, required this.username});
  @override
  State<_KasirDashboardView> createState() => _KasirDashboardViewState();
}

class _KasirDashboardViewState extends State<_KasirDashboardView>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isDarkMode = false;
  final bool _fabHovered = false;
  String _activeTab = 'beranda'; // beranda, kantin, analitik
  //  Colour helpers (pakai AppColors terpusat)
  Color get _primary => AppColors.adaptive(_isDarkMode).primary;
  Color get _bg => AppColors.adaptive(_isDarkMode).background;
  Color get _card => AppColors.adaptive(_isDarkMode).card;
  Color get _sidebar => AppColors.adaptive(_isDarkMode).surfaceLow;
  Color get _onSurf => AppColors.adaptive(_isDarkMode).textPrimary;
  Color get _onSurfVar => AppColors.adaptive(_isDarkMode).textSecondary;
  Color get _outlineVar => AppColors.adaptive(_isDarkMode).outline;
  Color get _surfLow => AppColors.adaptive(_isDarkMode).surfaceLow;
  Color get _surfHigh => AppColors.adaptive(_isDarkMode).surfaceHigh;
  Color get _secondary => AppColors.adaptive(_isDarkMode).peach;
  //  initState
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<KasirDashboardProvider>();
      p.loadTransactions();
      p.loadProducts();
      p.loadUsers();
      p.loadDisbursementData();
    });
  }

  //  Format rupiah
  String _rp(num amount) {
    final s = amount.toInt().toString();
    final buf = StringBuffer();
    int c = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (c > 0 && c % 3 == 0) buf.write('.');
      buf.write(s[i]);
      c++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _bg,
      drawer: isDesktop
          ? null
          : Drawer(
              backgroundColor: _sidebar,
              child: _buildSidebar(isDrawer: true),
            ),
      floatingActionButton: _buildFAB(),
      body: Row(
        children: [
          // Sidebar desktop
          if (isDesktop)
            Container(
              width: 256,
              height: double.infinity,
              decoration: BoxDecoration(
                color: _sidebar,
                border: Border(
                  right: BorderSide(color: _outlineVar.withOpacity(0.4)),
                ),
              ),
              child: _buildSidebar(),
            ),
          // Main area
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isDesktop),
                Expanded(
                  child: Consumer<KasirDashboardProvider>(
                    builder: (ctx, provider, _) {
                      if (provider.loadingTransactions &&
                          provider.orders.isEmpty) {
                        return Center(
                          child: CircularProgressIndicator(color: _primary),
                        );
                      }
                      Widget bodyContent;
                      if (_activeTab == 'kantin') {
                        bodyContent = _buildKantinPage(provider);
                      } else if (_activeTab == 'disbursement') {
                        bodyContent = _buildDisbursementPage(provider, isDesktop);
                      } else if (_activeTab == 'analitik') {
                        bodyContent = _buildAnalitikPage(provider);
                      } else {
                        bodyContent = SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.all(isDesktop ? 40 : 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSummaryCards(provider, isDesktop),
                              const SizedBox(height: 24),
                              _buildOrderTable(provider),
                              const SizedBox(height: 80),
                            ],
                          ),
                        );
                      }

                      return bodyContent;
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //
  // SIDEBAR
  //
  Widget _buildSidebar({bool isDrawer = false}) {
    return SafeArea(
        top: true,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // Brand
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Food Byte',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: _primary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Digital Food Court',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: _onSurfVar,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Nav items
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _navItem(
                      icon: Icons.home_rounded,
                      label: 'Beranda',
                      isActive: _activeTab == 'beranda',
                      onTap: () {
                        setState(() => _activeTab = 'beranda');
                        if (isDrawer) Navigator.pop(context);
                      },
                    ),
                    _navItem(
                      icon: Icons.storefront_rounded,
                      label: 'Kantin',
                      isActive: _activeTab == 'kantin',
                      onTap: () {
                        setState(() => _activeTab = 'kantin');
                        if (isDrawer) Navigator.pop(context);
                      },
                    ),
                    _navItem(
                      icon: Icons.account_balance_wallet_rounded,
                      label: 'Disbursement',
                      isActive: _activeTab == 'disbursement',
                      onTap: () {
                        setState(() => _activeTab = 'disbursement');
                        if (isDrawer) Navigator.pop(context);
                        context.read<KasirDashboardProvider>().loadDisbursementData();
                      },
                    ),
                    _navItem(
                      icon: Icons.analytics_rounded,
                      label: 'Analitik',
                      isActive: _activeTab == 'analitik',
                      onTap: () {
                        setState(() => _activeTab = 'analitik');
                        if (isDrawer) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              Divider(color: _outlineVar.withOpacity(0.85), thickness: 1.5),
              _navItem(
                icon: Icons.logout_rounded,
                label: 'Keluar',
                isActive: false,
                color: Colors.redAccent,
                onTap: () {
                  if (isDrawer) Navigator.pop(context);
                  _handleLogout();
                },
              ),
            ],
          ),
        ));
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required bool isActive,
    Color? color,
    required VoidCallback onTap,
  }) {
    final fg = color ?? (isActive ? Colors.white : _onSurfVar);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? _primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: _primary.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 13,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //
  // TOP APP BAR
  //
  Widget _buildTopBar(bool isDesktop) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 56,
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 16),
        decoration: BoxDecoration(
          color: _bg,
          border:
              Border(bottom: BorderSide(color: _outlineVar.withOpacity(0.5))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  if (!isDesktop)
                    IconButton(
                      icon: Icon(Icons.menu, color: _onSurf),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      tooltip: 'Buka menu',
                    ),
                  Expanded(
                    child: Text(
                      'Dashboard Kasir',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _onSurf,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                    color: _onSurfVar,
                  ),
                  onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
                  tooltip: 'Toggle Dark Mode',
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: _outlineVar.withOpacity(0.5),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Container(
                  constraints: const BoxConstraints(maxWidth: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: _primary,
                        child: Text(
                          widget.username.isNotEmpty
                              ? widget.username[0].toUpperCase()
                              : 'K',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.username,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _onSurf,
                          ),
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
    );
  }

  //
  // SUMMARY CARDS  (col-6 / col-3 / col-3)
  //
  Widget _buildSummaryCards(KasirDashboardProvider provider, bool isDesktop) {
    final paid =
        provider.orders.where((o) => o.status == OrderStatus.paid).toList();
    final totalRevenue = paid.fold<int>(
      0,
      (s, o) => s + o.total,
    );
    final totalTrx = provider.orders.length;
    final totalKantin = provider.totalKantin;
    if (isDesktop) {
      return Row(
        children: [
          Expanded(
            flex: 6,
            child: _buildRevenueCard(totalRevenue, paid.length),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: _buildSmallCard(
              icon: Icons.storefront_rounded,
              iconBg: AppColors.peach.withOpacity(0.15),
              iconFg: AppColors.peach,
              label: 'Total Kantin Aktif',
              value: '$totalKantin',
              unit: 'Unit',
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: _buildSmallCard(
              icon: Icons.swap_horiz_rounded,
              iconBg: AppColors.pastelBlue.withOpacity(0.1),
              iconFg: AppColors.pastelBlue,
              label: 'Total Transaksi',
              value: '$totalTrx',
              unit: 'Transaksi',
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        _buildRevenueCard(totalRevenue, paid.length),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSmallCard(
                icon: Icons.storefront_rounded,
                iconBg: AppColors.peach.withOpacity(0.15),
                iconFg: AppColors.peach,
                label: 'Total Kantin',
                value: '$totalKantin',
                unit: 'Unit',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSmallCard(
                icon: Icons.swap_horiz_rounded,
                iconBg: AppColors.pastelBlue.withOpacity(0.1),
                iconFg: AppColors.pastelBlue,
                label: 'Transaksi',
                value: '$totalTrx',
                unit: 'Total',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueCard(int revenue, int paidCount) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            bottom: -16,
            child: Transform.rotate(
              angle: 0.21,
              child: Icon(
                Icons.payments_rounded,
                size: 110,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Pendapatan Keseluruhan',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _rp(revenue),
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.trending_up,
                    size: 16,
                    color: AppColors.primaryLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$paidCount transaksi terbayar',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallCard({
    required IconData icon,
    required Color iconBg,
    required Color iconFg,
    required String label,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVar.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: iconFg),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _onSurfVar,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: _onSurf,
                  ),
                ),
                TextSpan(
                  text: '  $unit',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: _onSurfVar,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTable(KasirDashboardProvider provider) {
    final orders = provider.filteredOrders;
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _outlineVar.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: provider.tokenSearchController,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      color: _onSurf,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari nama / token',
                      hintStyle: TextStyle(color: _onSurfVar, fontSize: 12),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: _onSurfVar,
                      ),
                      filled: true,
                      fillColor: _surfLow,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                _headerBtn(
                  icon: Icons.download_rounded,
                  label: 'Export CSV',
                  isPrimary: true,
                  onTap: () => _exportToCSV(provider),
                ),
              ],
            ),
          ),
          //  Data
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 48,
                    color: _onSurfVar.withOpacity(0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada pesanan.',
                    style: TextStyle(
                      color: _onSurfVar,
                      fontFamily: 'PlusJakartaSans',
                    ),
                  ),
                ],
              ),
            )
          else if (MediaQuery.of(context).size.width >= 1024)
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2.3), // ID Transaksi
                1: FlexColumnWidth(1.5), // Pelanggan
                2: FlexColumnWidth(2.3), // Pesanan
                3: FlexColumnWidth(1.8), // Total
                4: FlexColumnWidth(1.5), // Status
                5: FlexColumnWidth(1.5), // Aksi
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                // Header Row
                TableRow(
                  decoration: BoxDecoration(
                    color: _surfLow,
                    border: Border(
                      bottom: BorderSide(color: _outlineVar.withOpacity(0.3)),
                    ),
                  ),
                  children: [
                    _tableHeader('ID Transaksi'),
                    _tableHeader('Pelanggan'),
                    _tableHeader('Pesanan'),
                    _tableHeader('Total'),
                    _tableHeader('Status'),
                    _tableHeader('Aksi'),
                  ],
                ),
                // Data Rows
                ...orders.map((o) {
                  final isPending = o.status == OrderStatus.sent ||
                      o.status == OrderStatus.draft;
                  final isPaid = o.status == OrderStatus.paid;
                  final isFailed = o.status == OrderStatus.failed;

                  Widget badge;
                  if (isPaid) {
                    badge = _chip('Success',
                        bg: const Color(0xFFDCFCE7),
                        fg: const Color(0xFF15803D));
                  } else if (isFailed) {
                    badge = _chip('Gagal',
                        bg: const Color(0xFFFFE4E6),
                        fg: const Color(0xFFBE123C));
                  } else {
                    badge = _chip('Pending',
                        bg: const Color(0xFFFFF7ED),
                        fg: const Color(0xFFC2410C));
                  }

                  Widget aksi;
                  if (isPaid || isFailed) {
                    aksi = TextButton(
                      onPressed: () => _showDetail(o),
                      style: TextButton.styleFrom(
                        foregroundColor: _primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Detail',
                          style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    );
                  } else {
                    aksi = _PressBtn(
                      label: 'Bayar Sekarang',
                      color: _primary,
                      onTap: () => _handlePay(o, provider),
                    );
                  }

                  return TableRow(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom:
                            BorderSide(color: _outlineVar.withOpacity(0.15)),
                      ),
                    ),
                    children: [
                      _tableCell(
                        Text(
                          o.token,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isPending ? AppColors.error : _onSurf,
                          ),
                        ),
                      ),
                      _tableCell(
                        Text(
                          o.customerName,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13.5,
                            color: _onSurf,
                          ),
                        ),
                      ),
                      _tableCell(
                        Text(
                          '${o.quantity} Porsi',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            color: _onSurfVar,
                          ),
                        ),
                      ),
                      _tableCell(
                        Text(
                          _rp(o.total),
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _onSurf,
                          ),
                        ),
                      ),
                      _tableCell(badge),
                      _tableCell(aksi),
                    ],
                  );
                }),
              ],
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              separatorBuilder: (_, __) =>
                  Divider(color: _outlineVar.withOpacity(0.15), height: 1),
              itemBuilder: (context, index) {
                final o = orders[index];
                final isPending = o.status == OrderStatus.sent ||
                    o.status == OrderStatus.draft;
                final isPaid = o.status == OrderStatus.paid;
                final isFailed = o.status == OrderStatus.failed;

                Widget badge;
                if (isPaid) {
                  badge = _chip('Success',
                      bg: const Color(0xFFDCFCE7), fg: const Color(0xFF15803D));
                } else if (isFailed) {
                  badge = _chip('Gagal',
                      bg: const Color(0xFFFFE4E6), fg: const Color(0xFFBE123C));
                } else {
                  badge = _chip('Pending',
                      bg: const Color(0xFFFFF7ED), fg: const Color(0xFFC2410C));
                }

                Widget aksi;
                if (isPaid || isFailed) {
                  aksi = TextButton(
                    onPressed: () => _showDetail(o),
                    style: TextButton.styleFrom(
                      foregroundColor: _primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Detail',
                        style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  );
                } else {
                  aksi = SizedBox(
                    width: double.infinity,
                    child: _PressBtn(
                      label: 'Bayar Sekarang',
                      color: _primary,
                      onTap: () => _handlePay(o, provider),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            o.token,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isPending ? AppColors.error : _onSurf,
                            ),
                          ),
                          badge,
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pelanggan: ${o.customerName}',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13.5,
                          color: _onSurf,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pesanan: ${o.quantity} Porsi',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          color: _onSurfVar,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total: ${_rp(o.total)}',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _onSurf,
                            ),
                          ),
                          if (isPaid || isFailed) aksi,
                        ],
                      ),
                      if (!isPaid && !isFailed) ...[
                        const SizedBox(height: 12),
                        aksi,
                      ],
                    ],
                  ),
                );
              },
            ),
          //  Footer
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            decoration: BoxDecoration(
              color: _surfLow,
              border: Border(
                top: BorderSide(color: _outlineVar.withOpacity(0.4)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tampilkan Transaksi:',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _onSurfVar,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  children: [10, 20, 50, -1].map((limit) {
                    final isSelected = provider.itemLimit == limit;
                    final String labelText = limit == -1 ? 'Semua' : '$limit';
                    return ChoiceChip(
                      label: Text(
                        labelText,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? Colors.white : _onSurfVar,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: _primary,
                      backgroundColor: _card,
                      checkmarkColor: Colors.white,
                      showCheckmark: false,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(
                          color: isSelected
                              ? _primary
                              : _outlineVar.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          provider.setItemLimit(limit);
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              provider.setItemLimit(-1); // Tampilkan semua pesanan
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Menampilkan semua riwayat pesanan!'),
                  backgroundColor: _primary,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: _surfLow,
                border: Border(
                  top: BorderSide(color: _outlineVar.withOpacity(0.3)),
                ),
              ),
              child: Center(
                child: Text(
                  provider.itemLimit == -1
                      ? 'Menampilkan Semua Riwayat (${orders.length} Transaksi)'
                      : 'Lihat Semua Riwayat',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _onSurfVar,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _tableCell(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: child,
      ),
    );
  }

  DataColumn _col(String label, {bool numeric = false}) {
    return DataColumn(
      numeric: numeric,
      label: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _onSurfVar,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  DataRow _dataRow(OrderItem order, KasirDashboardProvider provider) {
    final isPending =
        order.status == OrderStatus.sent || order.status == OrderStatus.draft;
    final isPaid = order.status == OrderStatus.paid;
    final isFailed = order.status == OrderStatus.failed;
    Widget badge;
    if (isPaid) {
      badge = _chip(
        'Success',
        bg: const Color(0xFFDCFCE7),
        fg: const Color(0xFF15803D),
      );
    } else if (isFailed) {
      badge = _chip(
        'Gagal',
        bg: const Color(0xFFFFE4E6),
        fg: const Color(0xFFBE123C),
      );
    } else {
      badge = _chip(
        'Pending',
        bg: const Color(0xFFFFF7ED),
        fg: const Color(0xFFC2410C),
      );
    }
    Widget aksi;
    if (isPaid || isFailed) {
      aksi = TextButton(
        onPressed: () => _showDetail(order),
        style: TextButton.styleFrom(
          foregroundColor: _primary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text(
          'Detail',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );
    } else {
      aksi = _PressBtn(
        label: 'Bayar Sekarang',
        color: _primary,
        onTap: () => _handlePay(order, provider),
      );
    }
    return DataRow(
      color: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.hovered)) {
          return _surfHigh.withOpacity(0.5);
        }
        return null;
      }),
      cells: [
        DataCell(
          Text(
            order.token,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isPending ? AppColors.error : _onSurf,
            ),
          ),
        ),
        DataCell(
          Text(
            order.customerName,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14,
              color: _onSurf,
            ),
          ),
        ),
        DataCell(
          Text(
            '${order.productName} ${order.quantity}',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              color: _onSurfVar,
            ),
          ),
        ),
        DataCell(
          Text(
            _rp(order.total),
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _onSurf,
            ),
          ),
        ),
        DataCell(Center(child: badge)),
        DataCell(aksi),
      ],
    );
  }

  Widget _chip(String label, {required Color bg, required Color fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _headerBtn({
    required IconData icon,
    required String label,
    bool isPrimary = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isPrimary ? _primary : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: isPrimary
              ? null
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _outlineVar.withOpacity(0.6)),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isPrimary ? Colors.white : _onSurfVar,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isPrimary ? Colors.white : _onSurfVar,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TOKEN SECTION (right panel)
  Widget _buildTokenSection(KasirDashboardProvider provider) {
    final pending = provider.orders
        .where(
          (o) => o.status == OrderStatus.sent || o.status == OrderStatus.draft,
        )
        .toList();
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVar.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Terima Token',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _onSurf,
                ),
              ),
              const Spacer(),
              if (pending.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${pending.length} Baru',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Search field
          TextField(
            controller: provider.tokenSearchController,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              color: _onSurf,
            ),
            decoration: InputDecoration(
              hintText: 'Cari token transaksi',
              hintStyle: TextStyle(color: _onSurfVar, fontSize: 12),
              prefixIcon: Icon(
                Icons.qr_code_scanner,
                size: 20,
                color: _onSurfVar,
              ),
              filled: true,
              fillColor: _surfLow,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Token cards
          if (pending.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(
                    Icons.token_outlined,
                    size: 40,
                    color: _onSurfVar.withOpacity(0.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tidak ada token pending.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: _onSurfVar,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          else
            ...pending.take(6).map((o) => _tokenCard(o, provider)),
        ],
      ),
    );
  }

  Widget _tokenCard(OrderItem order, KasirDashboardProvider provider) {
    final isExpired = DateTime.now().difference(order.createdAt).inHours >= 2;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedOpacity(
        opacity: isExpired ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _isDarkMode
                ? Colors.white.withOpacity(0.04)
                : AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _outlineVar.withOpacity(isExpired ? 0.3 : 0.6),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isExpired ? _surfLow : _primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.receipt_rounded,
                  size: 22,
                  color: isExpired ? _onSurfVar : _primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _onSurf,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 12, color: _onSurfVar),
                        const SizedBox(width: 3),
                        Text(
                          isExpired
                              ? 'Expired'
                              : 'Valid s/d ${_validUntil(order.createdAt)}',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            color: _onSurfVar,
                            decoration:
                                isExpired ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isExpired) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _outlineVar.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Invalid',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _onSurfVar,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 20),
                  onPressed: () => _confirmDeleteToken(order, provider),
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ] else ...[
                _PressBtn(
                  label: 'Redeem',
                  color: _secondary,
                  onTap: () => _handlePay(order, provider),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 20),
                  onPressed: () => _confirmDeleteToken(order, provider),
                  style: IconButton.styleFrom(
                    padding: const EdgeInsets.all(8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _validUntil(DateTime createdAt) {
    final exp = createdAt.add(const Duration(hours: 2));
    return '${exp.hour.toString().padLeft(2, '0')}:${exp.minute.toString().padLeft(2, '0')}';
  }

  void _showSuccessDialog({
    required BuildContext context,
    required String title,
    required String message,
    required IconData icon,
    Widget? customContent,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _primary.withOpacity(0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: _primary.withOpacity(0.1), width: 1.5),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glowing Icon ring
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: _primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _onSurf,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12.5,
                      height: 1.4,
                      color: _onSurfVar,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (customContent != null) ...[
                    const SizedBox(height: 12),
                    customContent,
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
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
                          fontSize: 14,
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
  }

  //
  // FAB
  //
  Widget _buildFAB() {
    final p = context.read<KasirDashboardProvider>();
    return FloatingActionButton.extended(
      onPressed: () {
        p.loadTransactions();
        p.loadProducts();
        p.loadUsers();
        _showSuccessDialog(
          context: context,
          title: 'Sinkronisasi Berhasil',
          message:
              'Seluruh data transaksi, menu produk, dan akun mitra kantin telah berhasil diperbarui ke kondisi paling terkini!',
          icon: Icons.cloud_done_rounded,
        );
      },
      elevation: 4,
      backgroundColor: _primary,
      hoverElevation: 6,
      icon: const Icon(Icons.sync_rounded, color: Colors.white),
      label: const Text(
        'Sinkron Data',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // ACTIONS / DIALOGS
  Future<void> _handlePay(
    OrderItem order,
    KasirDashboardProvider provider,
  ) async {
    final payResult = await showDialog<Map<String, dynamic>?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PayDialog(
        order: order,
        rp: _rp,
        primary: _primary,
        card: _card,
        onSurf: _onSurf,
        onSurfVar: _onSurfVar,
        kantinList: provider.kantinList,
      ),
    );
    if (payResult == null || payResult['paid'] != true) return;
    try {
      final method = payResult['method']?.toString() ?? 'cash';
      final ref = payResult['reference']?.toString();

      await ApiService.bayar(order.id, paymentMethod: method, paymentReference: ref);
      if (!mounted) return;
      final total = order.items != null && order.items!.isNotEmpty
          ? order.items!.fold<num>(
              0,
              (sum, it) =>
                  sum +
                  ((it['unit_price'] ?? it['price'] ?? 0) *
                      (it['quantity'] ?? it['qty'] ?? 1)))
          : (order.unitPrice * order.quantity);
      _showSuccessDialog(
        context: context,
        title: 'Pembayaran Berhasil',
        message: 'Transaksi berhasil dilunasi via ${method.toUpperCase()}!',
        icon: Icons.check_circle_rounded,
        customContent: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: _outlineVar.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Text(
                      'FOODBYTE COURT',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: _primary,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Struk Digital Pembayaran',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 9.5,
                        color: _onSurfVar.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: List.generate(
                    20,
                    (index) => Expanded(
                      child: Container(
                        height: 1.0,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        color: _onSurfVar.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Token',
                      style: TextStyle(
                          fontSize: 11,
                          color: _onSurfVar,
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.bold)),
                  Text('#${order.token}',
                      style: TextStyle(
                          fontSize: 11,
                          color: _onSurf,
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pelanggan',
                      style: TextStyle(
                          fontSize: 11,
                          color: _onSurfVar,
                          fontFamily: 'PlusJakartaSans')),
                  Text(order.customerName,
                      style: TextStyle(
                          fontSize: 11,
                          color: _onSurf,
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Metode Bayar',
                      style: TextStyle(
                          fontSize: 11,
                          color: _onSurfVar,
                          fontFamily: 'PlusJakartaSans')),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      method.toUpperCase(),
                      style: TextStyle(
                          fontSize: 10,
                          color: _primary,
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              if (ref != null && ref.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ref ID',
                        style: TextStyle(
                            fontSize: 10,
                            color: _onSurfVar.withOpacity(0.7),
                            fontFamily: 'PlusJakartaSans')),
                    Text(ref,
                        style: TextStyle(
                            fontSize: 10,
                            color: _onSurfVar,
                            fontFamily: 'PlusJakartaSans',
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: List.generate(
                    20,
                    (index) => Expanded(
                      child: Container(
                        height: 1.0,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        color: _onSurfVar.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
              ),
              Builder(builder: (context) {
                final Map<int, List<dynamic>> grouped = {};
                if (order.items != null && order.items!.isNotEmpty) {
                  for (final it in order.items!) {
                    final int canteenId = (it['user_id'] as num?)?.toInt() ??
                        int.tryParse((it['userId'] ?? '').toString()) ??
                        0;
                    grouped.putIfAbsent(canteenId, () => []).add(it);
                  }
                } else {
                  grouped[order.userId] = [
                    {
                      'product_name': order.productName,
                      'quantity': order.quantity,
                      'unit_price': order.unitPrice,
                    }
                  ];
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rincian Belanja:',
                        style: TextStyle(
                            fontSize: 11,
                            color: _onSurfVar,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'PlusJakartaSans')),
                    const SizedBox(height: 4),
                    ...grouped.entries.map((entry) {
                      final canteenId = entry.key;
                      final items = entry.value;
                      final canteen = provider.kantinList.firstWhere(
                        (k) =>
                            k['id'] == canteenId ||
                            k['id']?.toString() == canteenId.toString(),
                        orElse: () => <String, dynamic>{},
                      );
                      final canteenName =
                          canteen['name'] ?? canteen['username'] ?? 'Kantin';
                      final canteenHeader = canteenName;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: Text(
                              canteenHeader.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: _primary,
                                fontFamily: 'PlusJakartaSans',
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          ...items.map((it) {
                            final name =
                                it['product_name'] ?? it['name'] ?? 'Menu';
                            final qty = it['quantity'] ?? it['qty'] ?? 1;
                            final price = it['unit_price'] ?? it['price'] ?? 0;
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 2.5),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '- $name (x$qty)',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: _onSurf,
                                        fontFamily: 'PlusJakartaSans',
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _rp(price * qty),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: _onSurf,
                                      fontFamily: 'PlusJakartaSans',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                );
              }),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: List.generate(
                    20,
                    (index) => Expanded(
                      child: Container(
                        height: 1.0,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        color: _onSurfVar.withOpacity(0.2),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('TOTAL BAYAR',
                      style: TextStyle(
                          fontSize: 11.5,
                          color: _onSurf,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'PlusJakartaSans',
                          letterSpacing: 0.5)),
                  Text(_rp(total),
                      style: TextStyle(
                          fontSize: 15,
                          color: _primary,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'PlusJakartaSans')),
                ],
              ),
            ],
          ),
        ),
      );
      await provider.loadTransactions();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  void _showDetail(OrderItem order) {
    final provider = context.read<KasirDashboardProvider>();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _outlineVar.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: _primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Detail Transaksi',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _onSurf,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _outlineVar.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: _outlineVar.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            _dr('Token', order.token),
                            _dr('Pelanggan', order.customerName),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 110,
                                    child: Text(
                                      'Status',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 13,
                                        color: _onSurfVar,
                                      ),
                                    ),
                                  ),
                                  Text(': ',
                                      style: TextStyle(
                                          fontSize: 13, color: _onSurfVar)),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color:
                                              order.status == OrderStatus.paid
                                                  ? const Color(0xFFDCFCE7)
                                                  : const Color(0xFFFFF7ED),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          order.status == OrderStatus.paid
                                              ? 'SUCCESS'
                                              : order.status.name.toUpperCase(),
                                          style: TextStyle(
                                            fontFamily: 'PlusJakartaSans',
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                order.status == OrderStatus.paid
                                                    ? const Color(0xFF15803D)
                                                    : const Color(0xFFC2410C),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (order.notes.isNotEmpty)
                              _dr('Catatan', order.notes),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Rincian Menu:',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _onSurfVar,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: _outlineVar.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Builder(builder: (context) {
                              final Map<int, List<dynamic>> grouped = {};
                              if (order.items != null &&
                                  order.items!.isNotEmpty) {
                                for (final it in order.items!) {
                                  final int canteenId = (it['user_id'] as num?)
                                          ?.toInt() ??
                                      int.tryParse(
                                          (it['userId'] ?? '').toString()) ??
                                      0;
                                  grouped
                                      .putIfAbsent(canteenId, () => [])
                                      .add(it);
                                }
                              } else {
                                grouped[order.userId] = [
                                  {
                                    'product_name': order.productName,
                                    'quantity': order.quantity,
                                    'unit_price': order.unitPrice,
                                  }
                                ];
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ...grouped.entries.map((entry) {
                                    final canteenId = entry.key;
                                    final items = entry.value;
                                    final canteen =
                                        provider.kantinList.firstWhere(
                                      (k) =>
                                          k['id'] == canteenId ||
                                          k['id']?.toString() ==
                                              canteenId.toString(),
                                      orElse: () => <String, dynamic>{},
                                    );
                                    final canteenName = canteen['name'] ??
                                        canteen['username'] ??
                                        'Kantin';
                                    final canteenHeader = canteenName;

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 8, bottom: 4),
                                          child: Text(
                                            canteenHeader.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: _primary,
                                              fontFamily: 'PlusJakartaSans',
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                        ...items.map((it) {
                                          final name = it['product_name'] ??
                                              it['name'] ??
                                              'Menu';
                                          final qty =
                                              it['quantity'] ?? it['qty'] ?? 1;
                                          final price = it['unit_price'] ??
                                              it['price'] ??
                                              0;
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 3),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    '- $name (x$qty)',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: _onSurf,
                                                      fontFamily:
                                                          'PlusJakartaSans',
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _rp(price * qty),
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: _onSurf,
                                                    fontFamily:
                                                        'PlusJakartaSans',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      ],
                                    );
                                  }),
                                ],
                              );
                            }),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Divider(height: 1, thickness: 1),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _onSurf,
                                  ),
                                ),
                                Text(
                                  _rp(order.total),
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: _primary,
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
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        final provider = Provider.of<KasirDashboardProvider>(
                            context,
                            listen: false);
                        _confirmDeleteToken(order, provider);
                      },
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Tutup',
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
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteToken(
      OrderItem order, KasirDashboardProvider provider) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _outlineVar.withOpacity(0.4)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 24,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hapus Token?',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _onSurf,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Token #${order.token} untuk "${order.customerName}" akan dihapus dari daftar kasir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: _onSurfVar.withOpacity(0.8),
                      height: 1.4,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: _outlineVar.withOpacity(0.4)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              color: _onSurfVar,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Hapus',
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
                ],
              ),
            ),
          ),
        );
      },
    );

    if (ok == true) {
      try {
        await ApiService.deleteTransaksi(order.id);
        await provider.loadTransactions();
        if (!mounted) return;
        _showSuccessDialog(
          context: context,
          title: 'Berhasil Dihapus',
          message: 'Token berhasil dihapus dari sistem.',
          icon: Icons.check_circle_rounded,
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus token: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _dr(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                k,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  color: _onSurfVar,
                ),
              ),
            ),
            Text(': ', style: TextStyle(fontSize: 13, color: _onSurfVar)),
            Expanded(
              child: Text(
                v,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _onSurf,
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _handleLogout() async {
    final ok = await showDialog<bool>(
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
                color: _card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _outlineVar.withOpacity(0.2)),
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
                          color: AppColors.error.withOpacity(0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.error.withOpacity(0.2),
                              width: 1.5),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.error,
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
                          color: _onSurf,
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
                          color: _onSurfVar.withOpacity(0.8),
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
                                    color: _outlineVar.withOpacity(0.4)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(
                                "Batal",
                                style: TextStyle(
                                  color: _onSurfVar,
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
                                backgroundColor: AppColors.error,
                                foregroundColor: Colors.white,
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
    if (ok == true && mounted) {
      final navigator = Navigator.of(context);
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _exportToCSV(KasirDashboardProvider provider) async {
    try {
      final orders = provider.orders;
      if (orders.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Tidak ada data untuk diexport.'),
            backgroundColor: _primary,
          ),
        );
        return;
      }

      // Generate CSV content
      final csv = _generateCSVContent(orders);

      final now = DateTime.now();
      final filename =
          'transaksi_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.csv';

      await Clipboard.setData(ClipboardData(text: csv));

      String saveStatusMessage =
          'Laporan transaksi ($filename) berhasil disalin ke clipboard.';
      bool isSavedFile = false;

      if (!kIsWeb) {
        try {
          final downloadsDir =
              Directory('/Users/mauliahafifatunsolihah/Downloads');
          if (await downloadsDir.exists()) {
            final file = File('${downloadsDir.path}/$filename');
            await file.writeAsString(csv);
            saveStatusMessage =
                'Berkas CSV ($filename) berhasil dibuat & disimpan langsung di folder Downloads Anda!\n\nAnda dapat membuka berkas ini langsung menggunakan Microsoft Excel, Google Sheets, atau Numbers.';
            isSavedFile = true;
          }
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Gagal menyimpan berkas CSV di folder Downloads: $e\n\nLaporan transaksi berhasil disalin ke clipboard.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }

      if (!mounted) return;
      _showSuccessDialog(
        context: context,
        title: isSavedFile ? 'Berhasil Ekspor ke Excel' : 'Ekspor CSV Berhasil',
        message: saveStatusMessage,
        icon: isSavedFile
            ? Icons.grid_on_rounded
            : Icons.insert_drive_file_rounded,
        customContent: Container(
          width: double.infinity,
          height: 120,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primary.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _primary.withOpacity(0.1)),
          ),
          child: SingleChildScrollView(
            child: Text(
              csv,
              style: TextStyle(
                fontFamily: 'Courier',
                fontSize: 10,
                color: _onSurfVar,
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal export CSV: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _generateCSVContent(List<OrderItem> orders) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln(
      'ID Transaksi,Pelanggan,Produk,Jumlah,Harga Satuan (Rp),Total (Rp),Status,Tanggal,Catatan',
    );

    // Data rows
    for (final order in orders) {
      final cells = [
        _escapeCSV(order.token),
        _escapeCSV(order.customerName),
        _escapeCSV(order.productName),
        order.quantity.toString(),
        order.unitPrice.toString(),
        order.total.toString(),
        _escapeCSV(order.status == OrderStatus.paid
            ? 'SUCCESS'
            : order.status.name.toUpperCase()),
        order.createdAt.toString().split('.').first,
        _escapeCSV(order.notes),
      ];
      buffer.writeln(cells.join(','));
    }

    return buffer.toString();
  }

  String _escapeCSV(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}

// REUSABLE ANIMATED BUTTON
class _PressBtn extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PressBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });
  @override
  State<_PressBtn> createState() => _PressBtnState();
}

class _PressBtnState extends State<_PressBtn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  late final Animation<double> _scale = Tween(
    begin: 1.0,
    end: 0.93,
  ).animate(_ctrl);
  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// PAY CONFIRMATION DIALOG (HYBRID CASH, QRIS & E-WALLET)
class _PayDialog extends StatefulWidget {
  final OrderItem order;
  final String Function(num) rp;
  final Color primary, card, onSurf, onSurfVar;
  final List<Map<String, dynamic>> kantinList;

  const _PayDialog({
    required this.order,
    required this.rp,
    required this.primary,
    required this.card,
    required this.onSurf,
    required this.onSurfVar,
    required this.kantinList,
  });

  @override
  State<_PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends State<_PayDialog> {
  String _activeMethod = 'cash'; // 'cash', 'qris'

  // Tunai state
  final TextEditingController _cashController = TextEditingController();
  int _cashReceived = 0;
  int _change = 0;

  // QRIS state
  bool _loadingQr = false;
  String? _qrImageUrl;
  String? _paymentReference;
  int _qrisCountdown = 900; // 15 menit
  Timer? _countdownTimer;
  Timer? _pollingTimer;

  bool _isProcessing = false;
  bool _showItems = false;

  int get _total {
    final order = widget.order;
    if (order.items != null && order.items!.isNotEmpty) {
      return order.items!.fold<num>(
        0,
        (sum, it) =>
            sum +
            ((it['unit_price'] ?? it['price'] ?? 0) *
                (it['quantity'] ?? it['qty'] ?? 1)),
      ).toInt();
    }
    return order.unitPrice * order.quantity;
  }

  @override
  void initState() {
    super.initState();
    // Default cash diterima diset ke uang pas
    _cashReceived = _total;
    _cashController.text = _total.toString();
    _change = 0;
  }

  @override
  void dispose() {
    _cashController.dispose();
    _countdownTimer?.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _onMethodSelected(String method) {
    setState(() {
      _activeMethod = method;
    });

    if (method == 'qris' && _qrImageUrl == null && !_loadingQr) {
      _initQrisCharge();
    }
  }

  Future<void> _initQrisCharge() async {
    setState(() => _loadingQr = true);
    try {
      final res = await ApiService.createPaymentCharge(
        token: widget.order.token,
        paymentMethod: 'qris',
        amount: _total.toDouble(),
        customerName: widget.order.customerName,
      );

      if (!mounted) return;
      setState(() {
        _qrImageUrl = res['qr_image_url']?.toString();
        _paymentReference = res['payment_reference']?.toString();
        _loadingQr = false;
        _qrisCountdown = 900;
      });

      _startQrisTimers();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingQr = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat QRIS: $e')),
      );
    }
  }

  void _startQrisTimers() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_qrisCountdown > 0) {
        setState(() => _qrisCountdown--);
      } else {
        timer.cancel();
      }
    });

    // Polling status pembayaran setiap 3 detik
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (!mounted || _activeMethod != 'qris') {
        timer.cancel();
        return;
      }
      try {
        final statusRes = await ApiService.checkPaymentStatus(widget.order.token);
        if (statusRes['is_paid'] == true) {
          timer.cancel();
          _countdownTimer?.cancel();
          if (mounted) {
            Navigator.pop(context, {
              'paid': true,
              'method': 'qris',
              'reference': _paymentReference ?? statusRes['payment_reference'],
              'total': _total,
            });
          }
        }
      } catch (_) {}
    });
  }

  Future<void> _simulateQrisSuccess() async {
    setState(() => _isProcessing = true);
    try {
      final res = await ApiService.simulatePaymentSuccess(
        token: widget.order.token,
        paymentMethod: 'qris',
        paymentReference: _paymentReference,
      );

      if (!mounted) return;
      _countdownTimer?.cancel();
      _pollingTimer?.cancel();

      Navigator.pop(context, {
        'paid': true,
        'method': 'qris',
        'reference': res['payment_reference'] ?? _paymentReference,
        'total': _total,
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Simulasi gagal: $e')),
      );
    }
  }

  void _onCashChanged(String val) {
    final parsed = int.tryParse(val.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    setState(() {
      _cashReceived = parsed;
      _change = parsed - _total;
    });
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _total;
    final primary = widget.primary;
    final card = widget.card;
    final onSurf = widget.onSurf;
    final onSurfVar = widget.onSurfVar;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.12),
              blurRadius: 30,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Accent
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primary,
                        primary.withOpacity(0.95),
                        primary.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.payment_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Proses Pembayaran',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 16,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Text(
                              '#${widget.order.token}',
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 11,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOTAL TAGIHAN',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withOpacity(0.85),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.order.customerName,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 12.5,
                                  color: Colors.white.withOpacity(0.95),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            widget.rp(total),
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontSize: 22,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Method Selector Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: primary.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(
                          label: 'Tunai',
                          icon: Icons.payments_outlined,
                          isActive: _activeMethod == 'cash',
                          onTap: () => _onMethodSelected('cash'),
                        ),
                        _buildTabButton(
                          label: 'QRIS',
                          icon: Icons.qr_code_2_rounded,
                          isActive: _activeMethod == 'qris',
                          onTap: () => _onMethodSelected('qris'),
                        ),
                      ],
                    ),
                  ),
                ),

                // Content Panel Per Method
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _activeMethod == 'cash'
                        ? _buildCashPanel()
                        : _buildQrisPanel(),
                  ),
                ),

                // Accordion Item Summary
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: InkWell(
                    onTap: () => setState(() => _showItems = !_showItems),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: onSurfVar.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.receipt_long_rounded, size: 14, color: onSurfVar),
                              const SizedBox(width: 6),
                              Text(
                                'Rincian Pesanan Menu',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: onSurfVar,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            _showItems ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: onSurfVar,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (_showItems)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: onSurfVar.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: onSurfVar.withOpacity(0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.order.items != null && widget.order.items!.isNotEmpty)
                            ...widget.order.items!.map((it) {
                              final name = it['product_name'] ?? it['name'] ?? 'Menu';
                              final qty = it['quantity'] ?? it['qty'] ?? 1;
                              final price = it['unit_price'] ?? it['price'] ?? 0;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '- $name (x$qty)',
                                        style: TextStyle(fontSize: 11.5, color: onSurf),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      widget.rp(price * qty),
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: onSurf),
                                    ),
                                  ],
                                ),
                              );
                            })
                          else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${widget.order.productName} (x${widget.order.quantity})',
                                    style: TextStyle(fontSize: 11.5, color: onSurf)),
                                Text(widget.rp(widget.order.unitPrice * widget.order.quantity),
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: onSurf)),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),

                // Footer Buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: onSurfVar,
                            side: BorderSide(color: onSurfVar.withOpacity(0.25)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => Navigator.pop(context, null),
                          child: const Text(
                            'Batal',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      if (_activeMethod == 'cash') ...[
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: _cashReceived < total
                                ? null
                                : () {
                                    Navigator.pop(context, {
                                      'paid': true,
                                      'method': 'cash',
                                      'cash_received': _cashReceived,
                                      'change': _change,
                                      'total': total,
                                    });
                                  },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_outline_rounded, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'Selesaikan Bayar Tunai',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: Colors.white.withOpacity(0.95),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TAB BUTTON WIDGET
  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final primary = widget.primary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? primary : widget.onSurfVar.withOpacity(0.7),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                  color: isActive ? primary : widget.onSurfVar.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 1: TUNAI PANEL
  Widget _buildCashPanel() {
    final total = _total;
    final primary = widget.primary;
    final onSurf = widget.onSurf;
    final onSurfVar = widget.onSurfVar;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Total Belanja
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary.withOpacity(0.15)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Belanja',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: onSurfVar,
                ),
              ),
              Text(
                widget.rp(total),
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Input Uang Diterima dari Pelanggan
        TextField(
          controller: _cashController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: _onCashChanged,
          autofocus: true,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: onSurf,
          ),
          decoration: InputDecoration(
            labelText: 'Uang yang Diberikan Pelanggan',
            labelStyle: TextStyle(fontSize: 12, color: onSurfVar),
            prefixText: 'Rp ',
            prefixStyle: TextStyle(fontWeight: FontWeight.bold, color: primary),
            filled: true,
            fillColor: primary.withOpacity(0.04),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary, width: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Kembalian
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _cashReceived == 0
                ? onSurfVar.withOpacity(0.05)
                : _change >= 0
                    ? const Color(0xFF005F5A).withOpacity(0.07)
                    : AppColors.error.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _cashReceived == 0
                  ? onSurfVar.withOpacity(0.12)
                  : _change >= 0
                      ? const Color(0xFF005F5A).withOpacity(0.2)
                      : AppColors.error.withOpacity(0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _cashReceived == 0
                    ? 'Kembalian'
                    : _change >= 0
                        ? 'Kembalian'
                        : 'Uang Kurang',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _cashReceived == 0
                      ? onSurfVar
                      : _change >= 0
                          ? const Color(0xFF005F5A)
                          : AppColors.error,
                ),
              ),
              Text(
                _cashReceived == 0
                    ? '-'
                    : widget.rp(_change.abs()),
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: _cashReceived == 0
                      ? onSurfVar.withOpacity(0.4)
                      : _change >= 0
                          ? const Color(0xFF005F5A)
                          : AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  // TAB 2: QRIS PANEL
  Widget _buildQrisPanel() {
    final primary = widget.primary;
    final onSurfVar = widget.onSurfVar;

    if (_loadingQr) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primary),
            const SizedBox(height: 12),
            Text(
              'Menghasilkan QRIS Dinamis...',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: onSurfVar,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Kartu QRIS
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header QRIS ASPI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE11D48),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'QRIS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Pembayaran Digital',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 12, color: primary),
                      const SizedBox(width: 3),
                      Text(
                        _formatTimer(_qrisCountdown),
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Gambar QR Code Dinamis
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 175,
                  height: 175,
                  color: Colors.white,
                  child: (_qrImageUrl != null && _qrImageUrl!.isNotEmpty)
                      ? Image.network(
                          _qrImageUrl!,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                color: primary,
                                strokeWidth: 2,
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => _buildFallbackQrPattern(),
                        )
                      : _buildFallbackQrPattern(),
                ),
              ),
              const SizedBox(height: 10),

              Text(
                'FOODBYTE COURT KASIR TERPUSAT',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: primary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'NMID: ID102430099901 | Auto-Detect Scan',
                style: TextStyle(
                  fontSize: 9,
                  color: onSurfVar.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Instruksi untuk kasir
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: primary.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tunjukkan QR ini ke pelanggan untuk di-scan via GoPay, OVO, DANA, atau ShopeePay. Setelah pelanggan berhasil bayar, tekan "Konfirmasi Pembayaran Diterima".',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10.5,
                    color: onSurfVar,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tombol Konfirmasi Kasir & Muat Ulang QR
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005F5A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isProcessing ? null : _simulateQrisSuccess,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: const Text(
                  'Konfirmasi Pembayaran Diterima',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: _initQrisCharge,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: primary.withOpacity(0.1),
                foregroundColor: primary,
              ),
              tooltip: 'Muat Ulang QR',
            ),
          ],
        ),
      ],
    );
  }

  // Fallback visual QR Code saat offline
  Widget _buildFallbackQrPattern() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2_rounded, size: 90, color: widget.primary),
          const SizedBox(height: 6),
          Text(
            '#${widget.order.token}',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

// WIDGET HALAMAN KANTIN & ANALITIK KUSTOM (DASHBOARD KASIR)
extension _KasirDashboardPagesExtension on _KasirDashboardViewState {
  /// Halaman Daftar Kantin
  Widget _buildKantinPage(KasirDashboardProvider provider) {
    final list = provider.kantinList;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_rounded,
                size: 56, color: _onSurfVar.withOpacity(0.2)),
            const SizedBox(height: 16),
            Text(
              'Belum ada kantin yang terdaftar.',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _onSurfVar),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Banner Kantin
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _primary,
                    _primary.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withOpacity(0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ]),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text(
                          'MITRA UTAMA',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Food Court Food Byte',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Manajemen terpusat untuk ${list.length} stan kuliner aktif pilihan Anda.',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white24,
                  size: 80,
                )
              ],
            ),
          ),
          const SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Stan Kuliner',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: _onSurf,
                  letterSpacing: -0.4,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${list.length} Stan',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              childAspectRatio: 1.45,
            ),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final kantin = list[index];
              final name = kantin['name'] ??
                  kantin['nama'] ??
                  kantin['username'] ??
                  'Kantin';
              final phone =
                  kantin['phone'] ?? kantin['no_hp'] ?? 'Tidak ada kontak';
              final isActive = (kantin['status'] == null ||
                  kantin['status'] == 1 ||
                  kantin['status'] == 'active');

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: _outlineVar.withOpacity(0.3), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: _primary.withOpacity(0.08),
                          child: Icon(
                            Icons.storefront_rounded,
                            color: _primary,
                            size: 20,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFE8F5E9)
                                : const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFC62828),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isActive ? 'Aktif' : 'Non-aktif',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isActive
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFC62828),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    const Spacer(),
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: _onSurf,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 13, color: _onSurfVar.withOpacity(0.6)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            phone,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 12,
                              color: _onSurfVar.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Halaman Analitik Statistik Masing-masing Kantin
  Widget _buildAnalitikPage(KasirDashboardProvider provider) {
    final list = provider.kantinList;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_rounded,
                size: 56, color: _onSurfVar.withOpacity(0.2)),
            const SizedBox(height: 16),
            Text(
              'Belum ada data kantin untuk dianalisis.',
              style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _onSurfVar),
            ),
          ],
        ),
      );
    }

    // Hitung ringkasan total pendapatan kumulatif dari seluruh kantin
    final int grandTotalOmzet = provider.grandTotalOmzet;
    final int grandTotalTx = provider.orders.length;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Global Cumulative Performance Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _primary,
                    _primary.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL OMZET FOOD COURT',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.insights_rounded,
                              color: Colors.white, size: 12),
                          SizedBox(width: 4),
                          Text(
                            'LIVE DATA',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _rp(grandTotalOmzet),
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              color: Colors.white70, size: 16),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Transaksi',
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 10),
                              ),
                              Text(
                                '$grandTotalTx Sukses',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.store_mall_directory_outlined,
                              color: Colors.white70, size: 16),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Mitra Terdaftar',
                                style: TextStyle(
                                    color: Colors.white60, fontSize: 10),
                              ),
                              Text(
                                '${list.length} Stan Aktif',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),

          Text(
            'Analitik & Performa Mitra Kantin',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: _onSurf,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Laporan performa penjualan dan inventaris masing-masing stan kuliner secara berkala.',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              color: _onSurfVar,
            ),
          ),
          const SizedBox(height: 20),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 18),
            itemBuilder: (context, index) {
              final kantin = list[index];
              final name = kantin['name'] ??
                  kantin['nama'] ??
                  kantin['username'] ??
                  'Kantin';
              final kantinIdStr = kantin['id'].toString();

              final int kantinId = int.tryParse(kantinIdStr) ?? 0;

              final kantinPerf = provider.getKantinPerformance(kantinId);
              final int realOmzet = kantinPerf['realOmzet'] ?? 0;
              final int realTxCount = kantinPerf['realTxCount'] ?? 0;

              final int realProducts =
                  provider.products.where((p) => p.userId == kantinId).length;

              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                      color: _outlineVar.withOpacity(0.3), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.015),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: _primary.withOpacity(0.08),
                          child: Icon(
                            Icons.storefront_rounded,
                            color: _primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: _onSurf,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ID MITRA: #KNTN-0$kantinIdStr',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _onSurfVar.withOpacity(0.6),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.green.withOpacity(0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.trending_up_rounded,
                                  color: Colors.green, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                'Performa Baik',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 20),

                    // Styled Metric Capsules
                    Row(
                      children: [
                        // Card Omzet
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            decoration: BoxDecoration(
                              color: _primary.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.monetization_on_outlined,
                                        color: _primary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Omzet',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 10,
                                        color: _onSurfVar,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _rp(realOmzet),
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: _primary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Card Transaksi
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.pastelMintLight, // Soft Pastel Mint
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.shopping_cart_outlined,
                                        color: AppColors.primary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Proses',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 10,
                                        color: _onSurfVar,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$realTxCount Sukses',
                                  style: const TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Card Produk
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.pastelMint
                                  .withOpacity(0.4), // Soft Pastel Mint Tint
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.fastfood_outlined,
                                        color: AppColors.primary, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Menu',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        fontSize: 10,
                                        color: _onSurfVar,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$realProducts Varian',
                                  style: const TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =================================================================
  // HALAMAN DISBURSEMENT & AUTO-SETTLEMENT KASIR PUSAT
  // =================================================================

  Widget _buildDisbursementPage(KasirDashboardProvider provider, bool isDesktop) {
    if (provider.loadingDisbursement && provider.reconciliation == null) {
      return Center(
        child: CircularProgressIndicator(color: _primary),
      );
    }

    final rec = provider.reconciliation;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.all(isDesktop ? 32 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDisbursementHeroBanner(provider, isDesktop),
          const SizedBox(height: 24),
          if (rec != null) _buildReconciliationKpiMatrix(rec, isDesktop),
          const SizedBox(height: 32),
          _buildStanSettlementSection(provider, isDesktop),
          const SizedBox(height: 32),
          _buildDisbursementHistorySection(provider, isDesktop),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDisbursementHeroBanner(KasirDashboardProvider provider, bool isDesktop) {
    final hasUnsettled = provider.stanSettlements.any((s) => s.canDisburse);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _primary.withOpacity(0.85)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_graph_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'AUTO-SETTLEMENT & ZERO DISCREPANCY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Disbursement & Pembagian Omzet',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pencairan dana otomatis dari kasir pusat ke rekening masing-masing stan dengan pemisahan bagi hasil presisi tanpa risiko selisih dana.',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.88),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => provider.loadDisbursementData(),
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      tooltip: 'Segarkan Data',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.18),
                      ),
                    ),
                    if (hasUnsettled) ...[
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _showBatchDisbursementDialog(provider),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: const Text(
                          '⚡ Settle Semua Stan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_graph_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'AUTO-SETTLEMENT & ZERO DISCREPANCY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Disbursement & Pembagian Omzet',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pencairan dana otomatis dari kasir pusat ke rekening masing-masing stan dengan pemisahan bagi hasil presisi tanpa risiko selisih dana.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    color: Colors.white.withOpacity(0.88),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => provider.loadDisbursementData(),
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      tooltip: 'Segarkan Data',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.18),
                      ),
                    ),
                    if (hasUnsettled)
                      ElevatedButton.icon(
                        onPressed: () => _showBatchDisbursementDialog(provider),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: const Text(
                          '⚡ Settle Semua Stan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildReconciliationKpiMatrix(ReconciliationSummary rec, bool isDesktop) {
    final kpiCards = [
      _buildKpiCard(
        title: 'Uang Masuk Kasir Pusat',
        value: _rp(rec.totalCashierIn),
        subtitle: '${rec.totalPaidTransactions} Transaksi Lunas',
        icon: Icons.account_balance_wallet_rounded,
        accentColor: const Color(0xFF005F5A),
      ),
      _buildKpiCard(
        title: 'Total Omzet Mitra Stan',
        value: _rp(rec.totalStanGross),
        subtitle: 'Akumulasi seluruh stan',
        icon: Icons.storefront_rounded,
        accentColor: const Color(0xFF0284C7),
      ),
      _buildKpiCard(
        title: 'Komisi Kasir Pusat',
        value: _rp(rec.totalCommission),
        subtitle: 'Bagi hasil pengelola (5%)',
        icon: Icons.pie_chart_rounded,
        accentColor: const Color(0xFF7C3AED),
      ),
      _buildKpiCard(
        title: 'Audit Keseimbangan',
        value: rec.isBalanced ? '0 Selisih' : _rp(rec.discrepancy.abs()),
        subtitle: rec.isBalanced ? '🟢 Cocok & Seimbang 100%' : '⚠️ Perlu verifikasi',
        icon: rec.isBalanced ? Icons.verified_rounded : Icons.warning_amber_rounded,
        accentColor: rec.isBalanced ? const Color(0xFF059669) : Colors.red,
        isHighlight: true,
      ),
    ];

    if (isDesktop) {
      return Row(
        children: kpiCards
            .map((c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: c,
                  ),
                ))
            .toList(),
      );
    } else {
      return Column(
        children: kpiCards
            .map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: c,
                ))
            .toList(),
      );
    }
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlight ? accentColor.withOpacity(0.5) : _outlineVar.withOpacity(0.6),
          width: isHighlight ? 1.8 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _onSurfVar,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: isHighlight ? accentColor : _onSurf,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _onSurfVar,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStanSettlementSection(KasirDashboardProvider provider, bool isDesktop) {
    final stans = provider.stanSettlements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daftar Mitra Stan & Saldo Siap Cair',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _onSurf,
                letterSpacing: -0.4,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${stans.length} Mitra Stan',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (stans.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Belum ada mitra stan terdaftar.',
                style: TextStyle(color: _onSurfVar),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 2 : 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: isDesktop ? 260 : 275,
            ),
            itemCount: stans.length,
            itemBuilder: (ctx, index) {
              final stan = stans[index];
              return _buildStanCard(stan, provider);
            },
          ),
      ],
    );
  }

  Widget _buildStanCard(StanSettlementItem stan, KasirDashboardProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _outlineVar.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.storefront_rounded, color: _primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stan.stanName,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _onSurf,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${stan.bankName} • ${stan.accountNumber} (a/n ${stan.accountName})',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        color: _onSurfVar,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showEditStanAccountDialog(provider, stan),
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: _primary,
                tooltip: 'Edit Rekening & Komisi',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _surfLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Omzet Kotor', style: TextStyle(fontSize: 10.5, color: _onSurfVar), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(_rp(stan.unsettledGross), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: _onSurf)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('Komisi (${stan.commissionRate}%)', style: TextStyle(fontSize: 10.5, color: _onSurfVar), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        child: Text('-${_rp(stan.unsettledCommission)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Hak Bersih Siap Cair', style: TextStyle(fontSize: 10.5, color: _primary, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(_rp(stan.unsettledNet), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: _primary)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Sudah Cair: ${_rp(stan.disbursedNet)}',
                  style: TextStyle(fontSize: 11, color: _onSurfVar, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (stan.canDisburse)
                ElevatedButton.icon(
                  onPressed: () => _showSingleDisbursementDialog(provider, stan),
                  icon: const Icon(Icons.payments_rounded, size: 14),
                  label: const Text('Cairkan Dana', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, color: Colors.green, size: 14),
                      SizedBox(width: 4),
                      Text('Semua Lunas', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisbursementHistorySection(KasirDashboardProvider provider, bool isDesktop) {
    final history = provider.disbursementHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Riwayat Transaksi Pencairan Dana',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _onSurf,
                letterSpacing: -0.4,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _outlineVar.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${history.length} Transaksi Selesai',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _onSurfVar,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (history.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _outlineVar.withOpacity(0.4)),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.receipt_long_rounded, size: 42, color: _onSurfVar.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada riwayat transaksi pencairan dana.',
                    style: TextStyle(color: _onSurfVar, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _outlineVar.withOpacity(0.6)),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              separatorBuilder: (_, __) => Divider(color: _outlineVar.withOpacity(0.4), height: 1),
              itemBuilder: (ctx, index) {
                final h = history[index];
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF005F5A).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_rounded, color: Color(0xFF005F5A), size: 18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    h.stanName,
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: _onSurf,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _primary.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    h.code,
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Transfer ${h.bankName} (${h.accountNumber}) • Ref: ${h.paymentReference ?? '-'}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: _onSurfVar,
                              ),
                            ),
                            if (h.disbursedAt != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${h.disbursedAt!.day}/${h.disbursedAt!.month}/${h.disbursedAt!.year} ${h.disbursedAt!.hour.toString().padLeft(2, '0')}:${h.disbursedAt!.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(fontSize: 10, color: _onSurfVar.withOpacity(0.7)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _rp(h.netAmount),
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF005F5A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Komisi: ${_rp(h.commissionAmount)} (${h.commissionRate}%)',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: _onSurfVar,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showSingleDisbursementDialog(
    KasirDashboardProvider provider,
    StanSettlementItem stan,
  ) {
    String selectedMethod = 'Transfer BCA';
    final refController = TextEditingController(
      text: 'TRF-${stan.bankName}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final notesController = TextEditingController();
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            Future<void> submit() async {
              setModalState(() => isSubmitting = true);
              try {
                await provider.disburseStan(
                  stan.stanId,
                  ref: refController.text.trim(),
                  method: selectedMethod,
                  notes: notesController.text.trim(),
                );
                if (!dialogCtx.mounted) return;
                Navigator.pop(dialogCtx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pencairan dana untuk "${stan.stanName}" berhasil diproses!'),
                    backgroundColor: const Color(0xFF005F5A),
                  ),
                );
              } catch (e) {
                if (!dialogCtx.mounted) return;
                setModalState(() => isSubmitting = false);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal mencairkan dana: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return Dialog(
              backgroundColor: _card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.payments_rounded, color: _primary, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Konfirmasi Pencairan Dana',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _onSurf,
                                ),
                              ),
                              Text(
                                'Transfer dana omzet ke mitra stan',
                                style: TextStyle(fontSize: 12, color: _onSurfVar),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _surfLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Mitra Stan:', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text(stan.stanName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _onSurf)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Rekening Tujuan:', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text('${stan.bankName} - ${stan.accountNumber}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _onSurf)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Atas Nama:', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text(stan.accountName, style: TextStyle(fontSize: 12, color: _onSurfVar)),
                            ],
                          ),
                          const Divider(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Omzet Kotor:', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text(_rp(stan.unsettledGross), style: TextStyle(fontSize: 12, color: _onSurfVar)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Komisi Pengelola (${stan.commissionRate}%):', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text('-${_rp(stan.unsettledCommission)}', style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Nominal Ditransfer (Net):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              Text(_rp(stan.unsettledNet), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _primary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: refController,
                      decoration: InputDecoration(
                        labelText: 'Nomor Referensi Bank',
                        prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: 'Catatan Tambahan (Opsional)',
                        prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Konfirmasi & Settle', style: TextStyle(fontWeight: FontWeight.bold)),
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

  void _showBatchDisbursementDialog(
    KasirDashboardProvider provider,
  ) {
    final eligibleStans = provider.stanSettlements.where((s) => s.canDisburse).toList();
    final totalNet = eligibleStans.fold<int>(0, (sum, s) => sum + s.unsettledNet);

    final refController = TextEditingController(
      text: 'BATCH-AUTO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final notesController = TextEditingController();
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            Future<void> submit() async {
              setModalState(() => isSubmitting = true);
              try {
                await provider.disburseAllStans(
                  ref: refController.text.trim(),
                  notes: notesController.text.trim(),
                );
                if (!dialogCtx.mounted) return;
                Navigator.pop(dialogCtx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Auto-settlement untuk ${eligibleStans.length} stan berhasil diselesaikan!'),
                    backgroundColor: const Color(0xFF005F5A),
                  ),
                );
              } catch (e) {
                if (!dialogCtx.mounted) return;
                setModalState(() => isSubmitting = false);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal auto-settlement: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return Dialog(
              backgroundColor: _card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.bolt_rounded, color: _primary, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Batch Auto-Settlement',
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _onSurf,
                                ),
                              ),
                              Text(
                                'Cairkan seluruh saldo stan sekaligus',
                                style: TextStyle(fontSize: 12, color: _onSurfVar),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _surfLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Jumlah Stan Dicairkan:', style: TextStyle(fontSize: 12, color: _onSurfVar)),
                              Text('${eligibleStans.length} Mitra Stan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _onSurf)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total Dana Ditransfer (Net):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _onSurf)),
                              Text(_rp(totalNet), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _primary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: refController,
                      decoration: InputDecoration(
                        labelText: 'Kode Referensi Batch',
                        prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      decoration: InputDecoration(
                        labelText: 'Catatan Batch (Opsional)',
                        prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Eksekusi Settle Semua', style: TextStyle(fontWeight: FontWeight.bold)),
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

  void _showEditStanAccountDialog(
    KasirDashboardProvider provider,
    StanSettlementItem stan,
  ) {
    final bankController = TextEditingController(text: stan.bankName);
    final numController = TextEditingController(text: stan.accountNumber);
    final nameController = TextEditingController(text: stan.accountName);
    final commController = TextEditingController(text: stan.commissionRate.toString());
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setModalState) {
            Future<void> submit() async {
              setModalState(() => isSubmitting = true);
              try {
                final comm = double.tryParse(commController.text.trim()) ?? 5.0;
                await provider.updateStanAccount(
                  stan.stanId,
                  bankController.text.trim(),
                  numController.text.trim(),
                  nameController.text.trim(),
                  comm,
                );
                if (!dialogCtx.mounted) return;
                Navigator.pop(dialogCtx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Rekening & komisi stan "${stan.stanName}" berhasil diperbarui!'),
                    backgroundColor: const Color(0xFF005F5A),
                  ),
                );
              } catch (e) {
                if (!dialogCtx.mounted) return;
                setModalState(() => isSubmitting = false);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal menyimpan rekening: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return Dialog(
              backgroundColor: _card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text(
                      'Pengaturan Rekening & Komisi',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _onSurf,
                      ),
                    ),
                    Text(
                      'Mitra: ${stan.stanName}',
                      style: TextStyle(fontSize: 12, color: _onSurfVar),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: bankController,
                      decoration: InputDecoration(
                        labelText: 'Nama Bank / E-Wallet (BCA/Mandiri/BRI/DANA)',
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: numController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Nomor Rekening / No E-Wallet',
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Atas Nama Pemilik Rekening',
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: commController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Persentase Komisi Pengelola (%)',
                        suffixText: '%',
                        filled: true,
                        fillColor: _surfLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSubmitting ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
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
}
