import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/app_dialog.dart';

class PengaturanRekeningScreen extends StatefulWidget {
  final int userId;

  const PengaturanRekeningScreen({
    super.key,
    required this.userId,
  });

  @override
  State<PengaturanRekeningScreen> createState() => _PengaturanRekeningScreenState();
}

class _PengaturanRekeningScreenState extends State<PengaturanRekeningScreen> {
  late TextEditingController _bankController;
  late TextEditingController _numController;
  late TextEditingController _nameController;
  bool _isSubmitting = false;

  String? _selectedBank;
  bool _isCustomBank = false;

  // Daftar Lengkap Pilihan Bank & Dompet Digital di Indonesia
  static const List<String> _bankOptions = [
    'Bank BCA',
    'Bank Mandiri',
    'Bank BRI',
    'Bank BNI',
    'Bank BSI (Bank Syariah Indonesia)',
    'Bank BTN',
    'Bank CIMB Niaga',
    'Bank Permata',
    'Bank Danamon',
    'Bank Panin',
    'Bank Mega',
    'Bank Jatim',
    'Bank BJB',
    'Bank Jateng',
    'DANA Wallet',
    'GoPay',
    'OVO Cash',
    'ShopeePay',
    'LinkAja',
    'Bank Lainnya (Ketik Manual)',
  ];

  void _syncSelectedBank(String bank) {
    if (bank.trim().isEmpty) return;
    final bLower = bank.trim().toLowerCase();
    final match = _bankOptions.firstWhere(
      (b) {
        final opt = b.toLowerCase();
        if (opt == bLower) return true;
        if (bLower == 'bca' && opt.contains('bca')) return true;
        if (bLower == 'mandiri' && opt.contains('mandiri')) return true;
        if (bLower == 'bri' && opt.contains('bri')) return true;
        if (bLower == 'bni' && opt.contains('bni')) return true;
        if (bLower == 'bsi' && opt.contains('bsi')) return true;
        if (bLower == 'dana' && opt.contains('dana')) return true;
        if (bLower == 'gopay' && opt.contains('gopay')) return true;
        if (bLower == 'ovo' && opt.contains('ovo')) return true;
        if (bLower == 'shopeepay' && opt.contains('shopee')) return true;
        if (bLower == 'linkaja' && opt.contains('linkaja')) return true;
        return opt.contains(bLower) || bLower.contains(opt);
      },
      orElse: () => '',
    );

    if (match.isNotEmpty && match != 'Bank Lainnya (Ketik Manual)') {
      _selectedBank = match;
      _isCustomBank = false;
    } else {
      _selectedBank = 'Bank Lainnya (Ketik Manual)';
      _isCustomBank = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _bankController = TextEditingController();
    _numController = TextEditingController();
    _nameController = TextEditingController();

    // Listener agar kartu virtual terupdate real-time saat mengetik
    _bankController.addListener(_onFormUpdated);
    _numController.addListener(_onFormUpdated);
    _nameController.addListener(_onFormUpdated);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<DashboardKantinProvider>();
      provider.loadStanDisbursementInfo(widget.userId).then((_) {
        if (!mounted) return;
        final acc = provider.stanAccount;
        if (acc != null) {
          final bank = (acc['bank_name'] ?? '').toString();
          _bankController.text = bank;
          _numController.text = (acc['account_number'] ?? '').toString();
          _nameController.text = (acc['account_name'] ?? '').toString();
          _syncSelectedBank(bank);
        }
      });
    });
  }

  void _onFormUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _bankController.removeListener(_onFormUpdated);
    _numController.removeListener(_onFormUpdated);
    _nameController.removeListener(_onFormUpdated);
    _bankController.dispose();
    _numController.dispose();
    _nameController.dispose();
    super.dispose();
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

  Future<void> _saveAccount(DashboardKantinProvider provider, Color primaryColor) async {
    final bank = _bankController.text.trim();
    final num = _numController.text.trim();
    final name = _nameController.text.trim();

    if (bank.isEmpty || num.isEmpty || name.isEmpty) {
      AppDialog.showWarning(
        context: context,
        title: 'Data Belum Lengkap',
        message:
            'Mohon lengkapi seluruh kolom: Nama Bank, Nomor Rekening, dan Nama Pemilik Rekening sebelum menyimpan.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await provider.saveStanAccount(
        bank,
        num,
        name,
        provider.commissionRate,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppDialog.showSuccess(
        context: context,
        title: 'Rekening Berhasil Disimpan',
        message:
            'Informasi rekening bank pencairan dana ($bank - $num a.n $name) telah berhasil disimpan dan terverifikasi untuk proses pencairan dana otomatis oleh kasir pusat!',
        icon: Icons.verified_rounded,
        primaryColor: primaryColor,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppDialog.showError(
        context: context,
        title: 'Gagal Menyimpan Rekening',
        message: 'Terjadi kendala saat menyimpan rekening pencairan: $e',
      );
    }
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

    final acc = provider.stanAccount;
    if (acc != null &&
        _bankController.text.isEmpty &&
        _numController.text.isEmpty) {
      final bank = (acc['bank_name'] ?? '').toString();
      _bankController.text = bank;
      _numController.text = (acc['account_number'] ?? '').toString();
      _nameController.text = (acc['account_name'] ?? '').toString();
      _syncSelectedBank(bank);
    }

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
                  const SizedBox(height: 24),

                  if (provider.loadingDisbursement && provider.stanAccount == null)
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
                              'Memuat informasi rekening...',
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
                    // MAIN CONTENT: 2-COLUMN RESPONSIVE LAYOUT
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isDesktop = constraints.maxWidth >= 760;

                        final virtualCardWidget = _buildVirtualCardPreview(
                          bankName: _bankController.text,
                          accountNumber: _numController.text,
                          accountName: _nameController.text,
                          primaryColor: primaryColor,
                          isDark: isDark,
                        );

                        final cardSummaryWidget = _buildCardInfoSummaryCard(
                          provider: provider,
                          bankName: _bankController.text,
                          accountNumber: _numController.text,
                          accountName: _nameController.text,
                          cardColor: cardColor,
                          borderColor: borderColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                          primaryColor: primaryColor,
                          isDark: isDark,
                        );

                        final formCardWidget = _buildFormCard(
                          provider: provider,
                          saveAccount: () => _saveAccount(provider, primaryColor),
                          cardColor: cardColor,
                          borderColor: borderColor,
                          textColor: textColor,
                          subTextColor: subTextColor,
                          primaryColor: primaryColor,
                          isDark: isDark,
                        );

                        if (isDesktop) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Kolom Kiri: Kartu ATM Virtual + Ringkasan Status
                              SizedBox(
                                width: 350,
                                child: Column(
                                  children: [
                                    virtualCardWidget,
                                    const SizedBox(height: 16),
                                    cardSummaryWidget,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 22),

                              // Kolom Kanan: Formulir Konfigurasi yang Kompak & Terstruktur
                              Expanded(
                                child: formCardWidget,
                              ),
                            ],
                          );
                        } else {
                          // Layout Mobile / Tablet Compact
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 540),
                              child: Column(
                                children: [
                                  virtualCardWidget,
                                  const SizedBox(height: 16),
                                  cardSummaryWidget,
                                  const SizedBox(height: 18),
                                  formCardWidget,
                                ],
                              ),
                            ),
                          );
                        }
                      },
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
                        'FOOD BYTE • PENGATURAN REKENING',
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
                      'Pengaturan Rekening Bank',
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
                      'Konfigurasi rekening atau dompet digital tujuan pencairan omzet stan.',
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
                    Icons.account_balance_rounded,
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
  // VIRTUAL BANK / E-WALLET CARD (ATM PROPORTIONS)
  // =========================================================================
  Widget _buildVirtualCardPreview({
    required String bankName,
    required String accountNumber,
    required String accountName,
    required Color primaryColor,
    required bool isDark,
  }) {
    final cleanBank =
        bankName.trim().isEmpty ? 'BANK / E-WALLET' : bankName.trim().toUpperCase();
    final cleanNum = _formatCardNumber(accountNumber.trim());
    final cleanName = accountName.trim().isEmpty
        ? 'NAMA PEMILIK REKENING'
        : accountName.trim().toUpperCase();

    final cardGradient = _getBankGradient(cleanBank, isDark);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 390),
      decoration: BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.35 : 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Watermark concentric decorative rings
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ),
              ),
            ),
            // Subtle diagonal sheen line
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.08),
                      Colors.transparent,
                      Colors.black.withOpacity(0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: Realistic EMV Gold Chip & Bank Branding
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Metallic EMV Chip + Contactless Symbol
                      Row(
                        children: [
                          _buildRealisticEmvChip(),
                          const SizedBox(width: 10),
                          Transform.rotate(
                            angle: 1.5708, // 90 degrees
                            child: Icon(
                              Icons.wifi_rounded,
                              color: Colors.white.withOpacity(0.75),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      // Bank Name Pill + Card Type Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5.5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.28)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              cleanBank,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                cleanBank.contains('DANA') ||
                                        cleanBank.contains('GOPAY') ||
                                        cleanBank.contains('OVO') ||
                                        cleanBank.contains('SHOPEE')
                                    ? 'WALLET'
                                    : 'DEBIT',
                                style: const TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white70,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Row 2: Card Number (Monospace embossed style)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cleanNum,
                          style: const TextStyle(
                            fontFamily: 'Courier',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 2.2,
                            shadows: [
                              Shadow(
                                color: Colors.black45,
                                offset: Offset(0, 1.5),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (accountNumber.trim().isNotEmpty) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () =>
                              _copyToClipboard(accountNumber.trim(), 'Nomor Rekening'),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white.withOpacity(0.25)),
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Row 3: Cardholder Name & Verification Pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PEMILIK REKENING / BENEFICIARY',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withOpacity(0.65),
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              cleanName,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.3,
                                shadows: [
                                  Shadow(
                                    color: Colors.black38,
                                    offset: Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF34D399).withOpacity(0.6),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: Color(0xFF34D399),
                              size: 13,
                            ),
                            SizedBox(width: 4.5),
                            Text(
                              'Siap Transfer',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF6EE7B7),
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
          ],
        ),
      ),
    );
  }

  // Metallic EMV Gold Chip Generator
  Widget _buildRealisticEmvChip() {
    return Container(
      width: 42,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.5),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFDF7A),
            Color(0xFFE5B039),
            Color(0xFFFBE186),
            Color(0xFFBA8018),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFF8C5D08).withOpacity(0.45),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Container(
              height: 1,
              color: const Color(0xFF8C5D08).withOpacity(0.55),
            ),
          ),
          Center(
            child: Container(
              width: 1,
              color: const Color(0xFF8C5D08).withOpacity(0.55),
            ),
          ),
          Center(
            child: Container(
              width: 16,
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: const Color(0xFF8C5D08).withOpacity(0.55),
                  width: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // CARD INFO SUMMARY CARD (Side Card)
  // =========================================================================
  Widget _buildCardInfoSummaryCard({
    required DashboardKantinProvider provider,
    required String bankName,
    required String accountNumber,
    required String accountName,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required bool isDark,
  }) {
    final hasData = bankName.trim().isNotEmpty && accountNumber.trim().isNotEmpty;
    final commission = provider.commissionRate;
    final stanRatio = (100 - commission).toStringAsFixed(0);
    final kasirRatio = commission.toStringAsFixed(0);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 390),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 10,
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
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: (hasData ? const Color(0xFF10B981) : const Color(0xFFF59E0B))
                      .withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasData ? Icons.verified_user_rounded : Icons.pending_actions_rounded,
                  size: 16,
                  color: hasData ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasData ? 'Rekening Terdaftar Aktif' : 'Menunggu Konfigurasi',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    Text(
                      hasData
                          ? 'Siap menerima pencairan omzet'
                          : 'Lengkapi data untuk pencairan',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 10.5,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: borderColor.withOpacity(0.5), height: 1),
          const SizedBox(height: 12),
          _buildSummaryRow(
            'Bank / E-Wallet',
            bankName.trim().isEmpty ? 'Belum dipilih' : bankName.trim(),
            textColor,
            subTextColor,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'No. Rekening',
            accountNumber.trim().isEmpty ? 'Belum diisi' : accountNumber.trim(),
            textColor,
            subTextColor,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Atas Nama',
            accountName.trim().isEmpty ? 'Belum diisi' : accountName.trim(),
            textColor,
            subTextColor,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Skema Bagi Hasil',
            '$stanRatio% Stan • $kasirRatio% Kasir',
            textColor,
            subTextColor,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Pencairan Dana',
            'Otomatis Kasir Pusat',
            const Color(0xFF10B981),
            subTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color textColor,
    Color subTextColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 11.5,
            color: subTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // FORM CARD (COMPACT & PROPORTIONAL)
  // =========================================================================
  Widget _buildFormCard({
    required DashboardKantinProvider provider,
    required Future<void> Function() saveAccount,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required bool isDark,
  }) {
    final commissionRate = provider.commissionRate;
    final stanRate = (100 - commissionRate).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(22),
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
          // Header Form
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.5),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.edit_note_rounded, color: primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konfigurasi Rekening Tujuan',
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
                      'Pencairan dana otomatis dikirim ke rekening atau e-wallet ini',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        color: subTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: borderColor.withOpacity(0.5), height: 1),
          const SizedBox(height: 16),

          // 1. Pilihan Bank / Dompet Digital (Dropdown Langsung)
          Text(
            'Pilih Bank / Dompet Digital',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),

          // Dropdown Bank / E-Wallet Lengkap
          DropdownButtonFormField<String>(
            value: _selectedBank,
            isExpanded: true,
            dropdownColor: cardColor,
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: subTextColor, size: 20),
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.5,
              color: textColor,
            ),
            decoration: InputDecoration(
              hintText: 'Pilih bank atau dompet digital Anda...',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: subTextColor.withOpacity(0.65),
              ),
              prefixIcon: Icon(Icons.account_balance_outlined, size: 18, color: subTextColor),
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
            items: _bankOptions.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _selectedBank = val;
                if (val.contains('Ketik Manual')) {
                  _isCustomBank = true;
                  _bankController.clear();
                } else {
                  _isCustomBank = false;
                  _bankController.text = val;
                }
              });
            },
          ),

          // Input Nama Bank Kustom jika memilih opsi "Ketik Manual"
          if (_isCustomBank) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: _bankController,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                color: textColor,
              ),
              decoration: InputDecoration(
                labelText: 'Ketik Nama Bank / Lembaga Keuangan',
                labelStyle: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: subTextColor,
                ),
                hintText: 'Contoh: Bank Jatim, Bank BJB, dll.',
                hintStyle: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: subTextColor.withOpacity(0.6),
                ),
                prefixIcon: Icon(Icons.edit_note_rounded, size: 18, color: primaryColor),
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // 2. Account Number Input
          Text(
            'Nomor Rekening / No. HP E-Wallet',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _numController,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: 1370019283120 atau 081234567890',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: subTextColor.withOpacity(0.6),
              ),
              prefixIcon: Icon(Icons.credit_card_rounded, size: 18, color: subTextColor),
              suffixIcon: _numController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 16),
                      onPressed: () => _numController.clear(),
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
          const SizedBox(height: 14),

          // 3. Account Name Input
          Text(
            'Nama Pemilik Rekening Sesuai Buku Tabungan / E-Wallet',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: Ahmad Subagyo / Warung Barokah',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                color: subTextColor.withOpacity(0.6),
              ),
              prefixIcon: Icon(Icons.person_rounded, size: 18, color: subTextColor),
              suffixIcon: _nameController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 16),
                      onPressed: () => _nameController.clear(),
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
          const SizedBox(height: 18),

          // Info Banner Transparansi Compact
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primaryColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.shield_rounded, color: primaryColor, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pencairan dana otomatis mentransfer hak bersih omzet stan ($stanRate%) langsung ke rekening tujuan ini tanpa selisih dana.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      color: subTextColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Save Button (Compact & Proportional)
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  colors: [primaryColor, primaryColor.withOpacity(0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : saveAccount,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded, size: 18),
                label: Text(
                  _isSubmitting
                      ? 'Menyimpan...'
                      : 'Simpan & Verifikasi Rekening',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    letterSpacing: -0.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCardNumber(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return '•••• •••• •••• ••••';
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }

  LinearGradient _getBankGradient(String bankName, bool isDark) {
    final b = bankName.trim().toUpperCase();
    if (b.contains('BCA')) {
      return const LinearGradient(
        colors: [Color(0xFF002B59), Color(0xFF004990), Color(0xFF0066CC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('MANDIRI')) {
      return const LinearGradient(
        colors: [Color(0xFF001F3F), Color(0xFF003366), Color(0xFF0C508F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('BRI')) {
      return const LinearGradient(
        colors: [Color(0xFF003E78), Color(0xFF00529C), Color(0xFF006ECC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('BNI')) {
      return const LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF00695C), Color(0xFF00897B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('BSI')) {
      return const LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF006D5B), Color(0xFF00A27F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('DANA')) {
      return const LinearGradient(
        colors: [Color(0xFF0B63A5), Color(0xFF108EE9), Color(0xFF2FA2F5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('GOPAY')) {
      return const LinearGradient(
        colors: [Color(0xFF006A89), Color(0xFF0081A7), Color(0xFF00AFB9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('OVO')) {
      return const LinearGradient(
        colors: [Color(0xFF321A58), Color(0xFF4C2A86), Color(0xFF6B3FA0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (b.contains('SHOPEE')) {
      return const LinearGradient(
        colors: [Color(0xFFB82810), Color(0xFFEE4D2D), Color(0xFFFF6B4A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return LinearGradient(
      colors: isDark
          ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
          : [const Color(0xFF1E293B), const Color(0xFF334155)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
