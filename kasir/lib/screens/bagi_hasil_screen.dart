import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../models/kasir_models.dart';
import '../theme/app_colors.dart';
import 'pengaturan_rekening_screen.dart';

class BagiHasilScreen extends StatefulWidget {
  final int userId;

  const BagiHasilScreen({
    super.key,
    required this.userId,
  });

  @override
  State<BagiHasilScreen> createState() => _BagiHasilScreenState();
}

class _BagiHasilScreenState extends State<BagiHasilScreen> {
  late TextEditingController _historySearchController;
  String _historySearchQuery = '';

  @override
  void initState() {
    super.initState();
    _historySearchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardKantinProvider>().loadStanDisbursementInfo(widget.userId);
    });
  }

  @override
  void dispose() {
    _historySearchController.dispose();
    super.dispose();
  }

  String _formatPrice(int price) {
    final formatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(price);
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$label berhasil disalin ke clipboard: $text',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF006D66),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToPengaturanRekening() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => PengaturanRekeningScreen(userId: widget.userId),
          ),
        )
        .then((_) {
          if (!mounted) return;
          context.read<DashboardKantinProvider>().loadStanDisbursementInfo(widget.userId);
        });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardKantinProvider>();
    final isDark = provider.isDarkMode;
    final c = AppColors.adaptive(isDark);

    final primaryColor = c.primary;
    final bgColor = c.background;
    final cardColor = c.card;
    final borderColor = c.outline;
    final textColor = c.textPrimary;
    final subTextColor = c.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 0. HERO HEADER BANNER
                  _buildHeroBanner(
                    isDark: isDark,
                    textColor: textColor,
                    subTextColor: subTextColor,
                    primaryColor: primaryColor,
                    borderColor: borderColor,
                  ),
                  const SizedBox(height: 20),

                  if (provider.loadingDisbursement &&
                      provider.unsettledGross == 0 &&
                      provider.disbursedGross == 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: CircularProgressIndicator(
                                color: primaryColor,
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Memuat data bagi hasil & riwayat...',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    // 1. GRID 4 METRIK FINANSIAL (Saldo Bersih, Omzet Kotor, Komisi, Dicairkan)
                    _buildFinancialMetricsGrid(
                      provider: provider,
                      isDark: isDark,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      primaryColor: primaryColor,
                    ),
                    const SizedBox(height: 18),

                    // 2. REKENING STATUS STRIP & QUICK LINK TO PENGATURAN REKENING
                    _buildAccountStatusStrip(
                      provider: provider,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      primaryColor: primaryColor,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    // 3. RIWAYAT TRANSFER PENCAIRAN LANGSUNG
                    _buildHistorySection(
                      provider: provider,
                      isDark: isDark,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      primaryColor: primaryColor,
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 0. HERO BANNER (Standardized Navigation & Header)
  // =========================================================================
  Widget _buildHeroBanner({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF0B2522), const Color(0xFF003835)]
              : [const Color(0xFFE0F2F1), const Color(0xFFB2DFDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? const Color(0xFF005F5A).withOpacity(0.3)
              : const Color(0xFF80CBC4).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF005F5A).withOpacity(isDark ? 0.15 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 650;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tombol Kembali Ke Dashboard
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.6),
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : const Color(0xFF80CBC4).withOpacity(0.3),
                    ),
                  ),
                ),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: isDark ? Colors.white : const Color(0xFF005F5A),
                  size: 18,
                ),
                tooltip: 'Kembali ke Beranda',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? const Color(0xFF7DD6CE)
                                : const Color(0xFF005F5A))
                            .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'FOOD BYTE • REVENUE & SETTLEMENT',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFF7DD6CE)
                              : const Color(0xFF005F5A),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Bagi Hasil & Rekening',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isMobile ? 26 : 34,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF0A2B27),
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pemisahan omzet presisi & riwayat transfer bagi hasil stan.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isMobile ? 13 : 14.5,
                        color: isDark
                            ? Colors.white.withOpacity(0.7)
                            : const Color(0xFF2C5E5A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(isDark ? 0.05 : 0.45),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 46,
                    color:
                        isDark ? const Color(0xFF7DD6CE) : const Color(0xFF005F5A),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // =========================================================================
  // 1. FINANCIAL METRICS GRID (4 Cards: Saldo Bersih, Omzet Kotor, Komisi, Dicairkan)
  // =========================================================================
  Widget _buildFinancialMetricsGrid({
    required DashboardKantinProvider provider,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
  }) {
    final unsettledNet = provider.unsettledNet;
    final unsettledGross = provider.unsettledGross;
    final unsettledCommission = provider.unsettledCommission;
    final disbursedNet = provider.disbursedNet;
    final commissionRate = provider.commissionRate;
    final stanRate = 100 - commissionRate;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardNet = _buildMetricCard(
          title: 'Saldo Bersih Siap Cair',
          value: _formatPrice(unsettledNet),
          subtitle: 'Hak bersih stan siap dicairkan',
          tagText: '${stanRate.toStringAsFixed(0)}% Hak Stan',
          icon: Icons.account_balance_wallet_rounded,
          accentColor: const Color(0xFF10B981),
          cardColor: cardColor,
          borderColor: borderColor,
          textColor: textColor,
          subTextColor: subTextColor,
          isDark: isDark,
        );

        final cardGross = _buildMetricCard(
          title: 'Omzet Kotor Menunggu',
          value: _formatPrice(unsettledGross),
          subtitle: 'Total penjualan bruto belum dicairkan',
          tagText: '100% Bruto',
          icon: Icons.storefront_rounded,
          accentColor: const Color(0xFF2563EB),
          cardColor: cardColor,
          borderColor: borderColor,
          textColor: textColor,
          subTextColor: subTextColor,
          isDark: isDark,
        );

        final cardCommission = _buildMetricCard(
          title: 'Potongan Komisi (${commissionRate.toStringAsFixed(0)}%)',
          value: '- ${_formatPrice(unsettledCommission)}',
          subtitle: 'Biaya operasional & sistem kasir pusat',
          tagText: '${commissionRate.toStringAsFixed(0)}% Kasir',
          icon: Icons.pie_chart_rounded,
          accentColor: const Color(0xFFE11D48),
          cardColor: cardColor,
          borderColor: borderColor,
          textColor: textColor,
          subTextColor: subTextColor,
          isDark: isDark,
        );

        final cardDisbursed = _buildMetricCard(
          title: 'Total Sudah Dicairkan',
          value: _formatPrice(disbursedNet),
          subtitle: 'Dana bersih telah ditransfer ke stan',
          tagText: 'Sukses Ditransfer',
          icon: Icons.verified_rounded,
          accentColor: const Color(0xFF0D9488),
          cardColor: cardColor,
          borderColor: borderColor,
          textColor: textColor,
          subTextColor: subTextColor,
          isDark: isDark,
        );

        if (constraints.maxWidth < 680) {
          return Column(
            children: [
              cardNet,
              const SizedBox(height: 12),
              cardGross,
              const SizedBox(height: 12),
              cardCommission,
              const SizedBox(height: 12),
              cardDisbursed,
            ],
          );
        } else if (constraints.maxWidth < 1100) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cardNet),
                  const SizedBox(width: 14),
                  Expanded(child: cardGross),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: cardCommission),
                  const SizedBox(width: 14),
                  Expanded(child: cardDisbursed),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: cardNet),
            const SizedBox(width: 14),
            Expanded(child: cardGross),
            const SizedBox(width: 14),
            Expanded(child: cardCommission),
            const SizedBox(width: 14),
            Expanded(child: cardDisbursed),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required String tagText,
    required IconData icon,
    required Color accentColor,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                    fontWeight: FontWeight.w700,
                    color: subTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: textColor,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tagText,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10.5,
                    color: subTextColor.withOpacity(0.85),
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
  }

  // =========================================================================
  // 2. REKENING STATUS STRIP & QUICK LINK TO PENGATURAN REKENING
  // =========================================================================
  Widget _buildAccountStatusStrip({
    required DashboardKantinProvider provider,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required bool isDark,
  }) {
    final acc = provider.stanAccount;
    final hasAccount = acc != null &&
        (acc['account_number'] ?? '').toString().trim().isNotEmpty;

    final bankName = hasAccount ? (acc['bank_name'] ?? '').toString() : '';
    final accNum = hasAccount ? (acc['account_number'] ?? '').toString() : '';
    final accName = hasAccount ? (acc['account_name'] ?? '').toString() : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasAccount
              ? borderColor.withOpacity(0.8)
              : const Color(0xFFF59E0B).withOpacity(0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.15 : 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 620;

          final iconWidget = Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: (hasAccount ? primaryColor : const Color(0xFFF59E0B))
                  .withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasAccount
                  ? Icons.account_balance_rounded
                  : Icons.pending_actions_rounded,
              size: 20,
              color: hasAccount ? primaryColor : const Color(0xFFF59E0B),
            ),
          );

          final textWidget = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    hasAccount
                        ? 'Rekening Tujuan Pencairan Dana'
                        : 'Rekening Pencairan Belum Diatur',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: (hasAccount
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B))
                          .withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      hasAccount ? 'Terverifikasi' : 'Perlu Diisi',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: hasAccount
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                hasAccount
                    ? '$bankName • $accNum a.n $accName'
                    : 'Atur rekening bank atau e-wallet agar kasir pusat dapat mentransfer bagi hasil stan Anda.',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11.5,
                  color: subTextColor,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );

          final buttonWidget = ElevatedButton.icon(
            onPressed: _navigateToPengaturanRekening,
            icon: Icon(
              hasAccount ? Icons.settings_rounded : Icons.add_circle_rounded,
              size: 15,
              color: Colors.white,
            ),
            label: Text(
              hasAccount ? 'Kelola Rekening' : 'Atur Rekening Sekarang',
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

          if (isSmall) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    iconWidget,
                    const SizedBox(width: 12),
                    Expanded(child: textWidget),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: buttonWidget,
                ),
              ],
            );
          }

          return Row(
            children: [
              iconWidget,
              const SizedBox(width: 14),
              Expanded(child: textWidget),
              const SizedBox(width: 14),
              buttonWidget,
            ],
          );
        },
      ),
    );
  }

  // =========================================================================
  // 3. RIWAYAT TRANSFER PENCAIRAN (SETTLEMENT HISTORY)
  // =========================================================================
  Widget _buildHistorySection({
    required DashboardKantinProvider provider,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
  }) {
    final rawHistory = provider.stanDisbursementHistory;

    // Filter pencarian berdasarkan kode, referensi, atau nama bank
    final history = rawHistory.where((item) {
      if (_historySearchQuery.isEmpty) return true;
      final q = _historySearchQuery.toLowerCase();
      final code = item.code.toLowerCase();
      final ref = (item.paymentReference ?? '').toLowerCase();
      final bank = item.bankName.toLowerCase();
      final accNum = item.accountNumber.toLowerCase();
      return code.contains(q) ||
          ref.contains(q) ||
          bank.contains(q) ||
          accNum.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar untuk riwayat
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor.withOpacity(0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.receipt_long_rounded, color: primaryColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Riwayat Transfer Pencairan Dana',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Daftar omzet stan yang telah ditransfer oleh kasir pusat',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              color: subTextColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primaryColor.withOpacity(0.25)),
                    ),
                    child: Text(
                      '${history.length} Transaksi',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _historySearchController,
                onChanged: (val) {
                  setState(() => _historySearchQuery = val.trim());
                },
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.5,
                  color: textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari kode settlement, no referensi, atau bank...',
                  hintStyle: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    color: subTextColor.withOpacity(0.6),
                  ),
                  prefixIcon: Icon(Icons.search_rounded, size: 20, color: subTextColor),
                  suffixIcon: _historySearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          onPressed: () {
                            _historySearchController.clear();
                            setState(() => _historySearchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withOpacity(0.04)
                      : const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor.withOpacity(0.8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: borderColor.withOpacity(0.8)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: primaryColor, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List Transaksi Pencairan
        if (history.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor.withOpacity(0.8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.04)
                        : Colors.black.withOpacity(0.03),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.history_toggle_off_rounded,
                    size: 48,
                    color: subTextColor.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _historySearchQuery.isNotEmpty
                      ? 'Tidak Ada Pencairan Sesuai Pencarian'
                      : 'Belum Ada Riwayat Pencairan Dana',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _historySearchQuery.isNotEmpty
                      ? 'Coba gunakan kata kunci pencarian yang lain.'
                      : 'Dana omzet stan yang telah ditransfer oleh kasir pusat akan otomatis tercatat dan tersimpan rapi di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    color: subTextColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final item = history[idx];
              return _buildHistoryItemCard(
                item: item,
                isDark: isDark,
                cardColor: cardColor,
                borderColor: borderColor,
                textColor: textColor,
                subTextColor: subTextColor,
                primaryColor: primaryColor,
              );
            },
          ),
      ],
    );
  }

  Widget _buildHistoryItemCard({
    required DisbursementRecord item,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
  }) {
    final formattedDate = item.disbursedAt != null
        ? DateFormat('dd MMM yyyy • HH:mm').format(item.disbursedAt!)
        : 'Waktu Tidak Tercatat';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.18 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Code Badge + Net Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Code with copy button
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: primaryColor.withOpacity(0.2)),
                    ),
                    child: Text(
                      item.code,
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    tooltip: 'Salin Kode',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    color: subTextColor,
                    onPressed: () =>
                        _copyToClipboard(item.code, 'Kode Pencairan'),
                  ),
                ],
              ),
              // Net Amount Received
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.25),
                  ),
                ),
                child: Text(
                  '+ ${_formatPrice(item.netAmount)}',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF10B981),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Destination Bank & Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.account_balance_rounded, size: 15, color: primaryColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item.bankName} • ${item.accountNumber} (${item.accountName})',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule_rounded, size: 13, color: subTextColor),
                  const SizedBox(width: 4),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      color: subTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Financial Breakdown Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8.5),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.03)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor.withOpacity(0.6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Omzet Bruto: ${_formatPrice(item.grossAmount)}',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    color: subTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Komisi (${item.commissionRate}%): - ${_formatPrice(item.commissionAmount)}',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    color: Color(0xFFE11D48),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // Row 4: Reference & Notes if any
          if ((item.paymentReference != null &&
                  item.paymentReference!.isNotEmpty) ||
              (item.notes != null && item.notes!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (item.paymentReference != null &&
                    item.paymentReference!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFF2563EB).withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      'Ref: ${item.paymentReference}',
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                if (item.notes != null && item.notes!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.06)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Catatan: ${item.notes}',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10.5,
                        fontStyle: FontStyle.italic,
                        color: subTextColor,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
