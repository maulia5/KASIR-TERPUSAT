import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/dashboard_kantin_provider.dart';
import '../theme/app_colors.dart';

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
  int _selectedTabIndex = 0;
  late TextEditingController _bankController;
  late TextEditingController _numController;
  late TextEditingController _nameController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _bankController = TextEditingController();
    _numController = TextEditingController();
    _nameController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<DashboardKantinProvider>();
      provider.loadStanDisbursementInfo(widget.userId).then((_) {
        if (!mounted) return;
        final acc = provider.stanAccount;
        if (acc != null) {
          _bankController.text = (acc['bank_name'] ?? '').toString();
          _numController.text = (acc['account_number'] ?? '').toString();
          _nameController.text = (acc['account_name'] ?? '').toString();
        }
      });
    });
  }

  @override
  void dispose() {
    _bankController.dispose();
    _numController.dispose();
    _nameController.dispose();
    super.dispose();
  }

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
    if (acc != null && _bankController.text.isEmpty && _numController.text.isEmpty) {
      _bankController.text = (acc['bank_name'] ?? '').toString();
      _numController.text = (acc['account_number'] ?? '').toString();
      _nameController.text = (acc['account_name'] ?? '').toString();
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Bagi Hasil & Rekening Stan',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: primaryColor, size: 22),
            tooltip: 'Segarkan Data',
            onPressed: () {
              provider.loadStanDisbursementInfo(widget.userId);
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: borderColor.withOpacity(0.5), height: 1),
        ),
      ),
      body: SafeArea(
        child: provider.loadingDisbursement && provider.unsettledGross == 0 && provider.disbursedGross == 0
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat informasi bagi hasil...',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // KARTU FINANSIAL BAGI HASIL & SALDO BERSIH
                        _buildFinancialCard(
                          provider,
                          isDark,
                          primaryColor,
                          cardColor,
                          borderColor,
                          textColor,
                          subTextColor,
                        ),
                        const SizedBox(height: 28),

                        // TABS PENGATURAN REKENING & RIWAYAT PENCAIRAN
                        Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor.withOpacity(0.6)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _buildTabButton(
                                        index: 0,
                                        icon: Icons.account_balance_rounded,
                                        title: 'Pengaturan Rekening',
                                        primaryColor: primaryColor,
                                        subTextColor: subTextColor,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _buildTabButton(
                                        index: 1,
                                        icon: Icons.history_rounded,
                                        title: 'Riwayat Pencairan',
                                        primaryColor: primaryColor,
                                        subTextColor: subTextColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(color: borderColor.withOpacity(0.4), height: 1),
                              _selectedTabIndex == 0
                                  ? _buildTabRekening(
                                      provider,
                                      isDark,
                                      primaryColor,
                                      textColor,
                                      subTextColor,
                                    )
                                  : _buildTabRiwayat(
                                      provider,
                                      isDark,
                                      primaryColor,
                                      textColor,
                                      subTextColor,
                                      borderColor,
                                    ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required IconData icon,
    required String title,
    required Color primaryColor,
    required Color subTextColor,
  }) {
    final isSelected = _selectedTabIndex == index;
    return InkWell(
      onTap: () {
        if (_selectedTabIndex != index) {
          setState(() => _selectedTabIndex = index);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? primaryColor : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? primaryColor : subTextColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? primaryColor : subTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // KARTU FINANSIAL UTAMA (SALDO BERSIH SIAP CAIR)
  // ============================================================================
  Widget _buildFinancialCard(
    DashboardKantinProvider provider,
    bool isDark,
    Color primaryColor,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final unsettledNet = provider.unsettledNet;
    final unsettledGross = provider.unsettledGross;
    final unsettledCommission = provider.unsettledCommission;
    final disbursedNet = provider.disbursedNet;
    final commissionRate = provider.commissionRate;
    final stanAcc = provider.stanAccount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? primaryColor.withOpacity(0.3) : primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(isDark ? 0.15 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon, Judul & Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: primaryColor,
                  size: 24,
                ),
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
                            'Saldo Bersih Siap Cair (Auto-Settlement)',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textColor,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF005F5A).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF005F5A).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Text(
                            '0 Selisih',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF005F5A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Bagi hasil stan ${(100 - commissionRate).toStringAsFixed(0)}% • Komisi pengelola kasir ${commissionRate.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Nominal Besar & Info Rekening
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;

              final leftWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rp ${_formatPrice(unsettledNet)}',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: primaryColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChip(
                        label: 'Omzet Kotor',
                        value: 'Rp ${_formatPrice(unsettledGross)}',
                        bgColor: Colors.grey.withOpacity(0.08),
                        textColor: textColor.withOpacity(0.85),
                      ),
                      _buildChip(
                        label: 'Komisi (${commissionRate.toStringAsFixed(0)}%)',
                        value: '-Rp ${_formatPrice(unsettledCommission)}',
                        bgColor: Colors.red.withOpacity(0.08),
                        textColor: Colors.redAccent,
                      ),
                      _buildChip(
                        label: 'Sudah Dicairkan',
                        value: 'Rp ${_formatPrice(disbursedNet)}',
                        bgColor: const Color(0xFF005F5A).withOpacity(0.08),
                        textColor: const Color(0xFF005F5A),
                      ),
                    ],
                  ),
                ],
              );

              final rightWidget = Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: borderColor.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 16,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          stanAcc != null && (stanAcc['account_number'] ?? '').toString().isNotEmpty
                              ? '${stanAcc['bank_name'] ?? 'Bank'} • ${stanAcc['account_number']}'
                              : 'Rekening Belum Diatur',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    if (stanAcc != null && stanAcc['account_name'] != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        'a.n ${stanAcc['account_name']}',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11.5,
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ],
                ),
              );

              if (isNarrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leftWidget,
                    const SizedBox(height: 18),
                    rightWidget,
                  ],
                );
              } else {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: leftWidget),
                    const SizedBox(width: 20),
                    rightWidget,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required String value,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor.withOpacity(0.8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // TAB 1: FORM PENGATURAN REKENING BANK
  // ============================================================================
  Widget _buildTabRekening(
    DashboardKantinProvider provider,
    bool isDark,
    Color primaryColor,
    Color textColor,
    Color subTextColor,
  ) {
    Future<void> saveAccount() async {
      final bank = _bankController.text.trim();
      final num = _numController.text.trim();
      final name = _nameController.text.trim();

      if (bank.isEmpty || num.isEmpty || name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua field rekening wajib diisi'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _isSubmitting = true);
      try {
        await provider.saveStanAccount(bank, num, name, provider.commissionRate);
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rekening bank pencairan berhasil disimpan!'),
            backgroundColor: Color(0xFF005F5A),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan rekening: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Edukasi Bagi Hasil
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primaryColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: primaryColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pencairan dana otomatis mentransfer hak bersih omzet stan (${(100 - provider.commissionRate).toStringAsFixed(0)}%) setelah dipotong komisi kasir pusat (${provider.commissionRate.toStringAsFixed(0)}%) secara transparan tanpa risiko selisih dana.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Nama Bank / Dompet Digital',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bankController,
            decoration: InputDecoration(
              hintText: 'Contoh: BCA, Mandiri, BRI, BNI, DANA',
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Nomor Rekening / No. HP E-Wallet',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _numController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Contoh: 1370019283120',
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Nama Pemilik Rekening Sesuai Buku Tabungan',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Contoh: Kantin Kantin2 Resmi / Ahmad Subagyo',
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : saveAccount,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: Text(
                _isSubmitting ? 'Menyimpan...' : 'Simpan Rekening Bank',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // TAB 2: RIWAYAT PENCAIRAN MASUK DARI KASIR PUSAT
  // ============================================================================
  Widget _buildTabRiwayat(
    DashboardKantinProvider provider,
    bool isDark,
    Color primaryColor,
    Color textColor,
    Color subTextColor,
    Color borderColor,
  ) {
    final history = provider.stanDisbursementHistory;

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history_toggle_off_rounded, size: 52, color: subTextColor.withOpacity(0.4)),
              const SizedBox(height: 12),
              Text(
                'Belum Ada Riwayat Pencairan Dana',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Dana hasil transaksi penjualan stan yang telah ditransfer oleh kasir pusat akan otomatis tercatat di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: subTextColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      itemCount: history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final item = history[idx];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor.withOpacity(0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.code,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  Text(
                    '+ Rp ${_formatPrice(item.netAmount)}',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF005F5A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.bankName} (${item.accountNumber})',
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
                  const SizedBox(width: 8),
                  Text(
                    'Ref: ${item.paymentReference ?? '-'}',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11.5,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Kotor: Rp ${_formatPrice(item.grossAmount)} • Komisi Kasir: -Rp ${_formatPrice(item.commissionAmount)} (${item.commissionRate}%)',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  color: subTextColor,
                ),
              ),
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Catatan: ${item.notes}',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: subTextColor,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
