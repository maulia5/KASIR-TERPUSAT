import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pesanan_provider.dart';
import '../models/kasir_models.dart';
import '../theme/app_colors.dart';

class PesananScreen extends StatelessWidget {
  const PesananScreen({
    super.key,
    required this.userId,
    this.existingTransaction,
  });

  final int userId;
  final Map<String, dynamic>? existingTransaction;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PesananProvider(),
      child: PesananScreenBody(
        userId: userId,
        existingTransaction: existingTransaction,
      ),
    );
  }
}

class PesananScreenBody extends StatefulWidget {
  const PesananScreenBody({
    super.key,
    required this.userId,
    this.existingTransaction,
  });

  final int userId;
  final Map<String, dynamic>? existingTransaction;

  @override
  State<PesananScreenBody> createState() => _PesananScreenBodyState();
}

class _PesananScreenBodyState extends State<PesananScreenBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<PesananProvider>();
      vm.loadProducts(widget.userId);
      vm.loadTransactions();
      if (widget.existingTransaction != null) {
        vm.applyExistingTransaction(widget.existingTransaction);
      }
    });
  }

  // Dialog Sukses yang adaptif terhadap tema global dashboard
  void _showSuccessOverlay(
    String token,
    ThemeData theme,
    bool isDark,
    Color cardColor,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final primaryColor = AppColors.primary;
        return Dialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.0),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 46,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Token Dibuat!',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.surfaceLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkOutline
                            : AppColors.accent.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          token.isEmpty ? '#TRX-882' : token,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: token));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text(
                                  'Token berhasil disalin ke clipboard!',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded,
                              size: 13, color: AppColors.primary),
                          label: const Text(
                            'Salin Kode',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        'Selesai',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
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

  void _showErrorPopup(String message) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Gagal Membuat Pesanan',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child:
                        const Text('OK', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(
    String hint,
    IconData icon,
    ThemeData theme,
    bool isDark,
    Color cardColor,
    Color borderColor,
  ) {
    final primaryColor = AppColors.primary;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: isDark ? Colors.grey[500] : const Color(0xFF94A3B8),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: isDark ? Colors.grey[400] : primaryColor,
        size: 18,
      ),
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PesananProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final c = AppColors.adaptive(isDark);
    final bgColor = c.background;
    final cardColor = c.card;
    final textColor = c.textPrimary;
    final subTextColor = c.textSecondary;
    final borderColor = c.outline;

    int tax = 0;
    int total = vm.subtotal;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isLargeScreen = constraints.maxWidth > 850;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    children: [
                      // Header Hero Banner dengan Tombol Kembali
                      _buildHeroBanner(
                        isLargeScreen,
                        theme,
                        isDark,
                        cardColor,
                        textColor,
                        subTextColor,
                        borderColor,
                      ),
                      const SizedBox(height: 28),

                      // Responsive Content Grid
                      if (isLargeScreen)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildFormCanvas(
                                vm,
                                theme,
                                isDark,
                                cardColor,
                                textColor,
                                borderColor,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 4,
                              child: _buildSummarySidebar(
                                vm,
                                tax,
                                total,
                                theme,
                                isDark,
                                cardColor,
                                textColor,
                                subTextColor,
                                borderColor,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildFormCanvas(
                              vm,
                              theme,
                              isDark,
                              cardColor,
                              textColor,
                              borderColor,
                            ),
                            const SizedBox(height: 20),
                            _buildSummarySidebar(
                              vm,
                              tax,
                              total,
                              theme,
                              isDark,
                              cardColor,
                              textColor,
                              subTextColor,
                              borderColor,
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
      ),
    );
  }

  Widget _buildHeroBanner(
    bool isLargeScreen,
    ThemeData theme,
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    Color borderColor,
  ) {
    return Container(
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
      child: Row(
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
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDark
                            ? const Color(0xFF7DD6CE)
                            : const Color(0xFF005F5A))
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'FOOD BYTE • SALES DESK',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? const Color(0xFF7DD6CE)
                          : const Color(0xFF005F5A),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Pembuatan Pesanan',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isLargeScreen ? 30 : 24,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF0A2B27),
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Buat token dan kelola pesanan makan/minum pelanggan secara instan.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isLargeScreen ? 14 : 12.5,
                    color: isDark
                        ? Colors.white.withOpacity(0.7)
                        : const Color(0xFF2C5E5A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isLargeScreen) ...[
            const SizedBox(width: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBHo-WJWLod4id4CTFJ3DHumunTc7ZwEkuie4LolIrVPU5ALAJ4pp5b0swxTm7hMndFXPWpLTHpnrTOOVzjQ9aCMgIT6Z0I0HS3gUz-cRneR_-QPgEi9qZ1UZGswKSSLiqV-AxcXM1WNgYhgU64-qYV8Grt3z5yu1Xxm92VglHcuO7Z_LsIAQ-wTAx99qrTyp2OdevCSq8DgssPnR1z85msxY3h62WbwqoSGznOFg_01IupKKdcVl1stK3SsLV4FjQcefXM97P3B0I',
                width: 240,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.store_rounded,
                  size: 80,
                  color: isDark
                      ? const Color(0xFF7DD6CE)
                      : const Color(0xFF005F5A),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormCanvas(
    PesananProvider vm,
    ThemeData theme,
    bool isDark,
    Color cardColor,
    Color textColor,
    Color borderColor,
  ) {
    final primaryColor = const Color(0xFF005F5A);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Switch hubungkan ke kantin sebelah
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sudah belanja di kantin lain?',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor.withOpacity(0.8),
                ),
              ),
              Switch(
                value: vm.isAppendMode,
                activeColor: primaryColor,
                onChanged: (val) => vm.setAppendMode(val),
              ),
            ],
          ),
          if (vm.isAppendMode) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      // Filter token aktif (pending) yang cocok dengan teks pencarian
                      return vm.orders
                          .where((o) =>
                              o.status == OrderStatus.sent ||
                              o.status == OrderStatus.draft)
                          .map((o) => o.token)
                          .where((token) => token
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase()));
                    },
                    onSelected: (String selection) {
                      vm.existingToken = selection;
                      vm.verifyExistingToken(selection);
                    },
                    fieldViewBuilder: (context, textEditingController,
                        focusNode, onFieldSubmitted) {
                      if (vm.existingToken.isNotEmpty &&
                          textEditingController.text != vm.existingToken) {
                        textEditingController.text = vm.existingToken;
                      }
                      return TextFormField(
                        controller: textEditingController,
                        focusNode: focusNode,
                        style: TextStyle(color: textColor, fontSize: 13.5),
                        onChanged: (val) {
                          vm.existingToken = val;
                        },
                        decoration: _inputStyle(
                          'Masukkan token kantin sebelah (misal: TRX-...)',
                          Icons.qr_code_scanner_rounded,
                          theme,
                          isDark,
                          isDark
                              ? const Color(0xFF1C1C1E)
                              : const Color(0xFFF8FAFC),
                          borderColor,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: vm.verifyingToken
                      ? null
                      : () => vm.verifyExistingToken(vm.existingToken),
                  child: vm.verifyingToken
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Verifikasi',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            if (vm.tokenVerificationError != null) ...[
              const SizedBox(height: 6),
              Text(
                vm.tokenVerificationError!,
                style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ],
            if (vm.existingToken.isNotEmpty &&
                vm.tokenVerificationError == null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Token terhubung: ${vm.existingToken}',
                    style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
          ],
          Text(
            'Nama Pelanggan',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: vm.customerController,
            enabled: !vm.isAppendMode || vm.existingToken.isEmpty,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: _inputStyle(
              'Masukkan nama pelanggan...',
              Icons.person_outline_rounded,
              theme,
              isDark,
              isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8FAFC),
              borderColor,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Menu Pesanan',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: BorderSide(color: primaryColor, width: 1.5),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: vm.addLine,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                label: const Text(
                  'Tambah Item',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      fontFamily: 'PlusJakartaSans'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (vm.loadingProducts)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: Color(0xFF005F5A)),
              ),
            )
          else if (vm.lines.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF18181B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 40,
                    color: isDark ? Colors.grey[700] : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada item pesanan yang ditambahkan.',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color:
                          isDark ? Colors.grey[500] : const Color(0xFF64748B),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vm.lines.length,
              itemBuilder: (context, index) {
                final line = vm.lines[index];

                // Cari detail produk terpilih secara real-time untuk render thumbnail gambar
                final selectedProduct = vm.products.firstWhere(
                  (p) => p.id == line.productId,
                  orElse: () => Product(
                      id: '', name: '', price: 0, stock: 0, imageUrl: ''),
                );

                return Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1C1C1E)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 520;
                      if (isMobile) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Pratinjau Thumbnail Dinamis
                                _buildProductThumbnail(selectedProduct, isDark),
                                const SizedBox(width: 12),

                                // Pemilihan Menu dropdown
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    dropdownColor: cardColor,
                                    isExpanded: true,
                                    style: TextStyle(
                                        color: textColor,
                                        fontSize: 13,
                                        fontFamily: 'PlusJakartaSans'),
                                    value: vm.products
                                            .any((p) => p.id == line.productId)
                                        ? line.productId
                                        : null,
                                    decoration: InputDecoration(
                                      hintText: 'Pilih Menu',
                                      hintStyle: const TextStyle(fontSize: 12),
                                      filled: true,
                                      fillColor: isDark
                                          ? const Color(0xFF141416)
                                          : Colors.white,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                            BorderSide(color: borderColor),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: primaryColor, width: 1.5),
                                      ),
                                    ),
                                    items: vm.products.map((p) {
                                      return DropdownMenuItem(
                                        value: p.id,
                                        child: Text(
                                          '${p.name} (${vm.formatCurrency(p.price)})',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) =>
                                        vm.updateLineProduct(index, val ?? ''),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Counter Kuantitas Kustom Plus-Minus melingkar
                                _buildQtyCounter(
                                    index, line.quantity, vm, isDark),

                                // Tombol Hapus item pesanan
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: Colors.red, size: 20),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.red.withOpacity(0.08),
                                    padding: const EdgeInsets.all(8),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                  onPressed: () => vm.removeLineAt(index),
                                ),
                              ],
                            ),
                          ],
                        );
                      } else {
                        return Row(
                          children: [
                            // Pratinjau Thumbnail Dinamis
                            _buildProductThumbnail(selectedProduct, isDark),
                            const SizedBox(width: 14),

                            // Pemilihan Menu dropdown
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                dropdownColor: cardColor,
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 13.5,
                                    fontFamily: 'PlusJakartaSans'),
                                value: vm.products
                                        .any((p) => p.id == line.productId)
                                    ? line.productId
                                    : null,
                                decoration: InputDecoration(
                                  hintText: 'Pilih Menu',
                                  hintStyle: const TextStyle(fontSize: 13),
                                  filled: true,
                                  fillColor: isDark
                                      ? const Color(0xFF141416)
                                      : Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: primaryColor, width: 1.5),
                                  ),
                                ),
                                items: vm.products.map((p) {
                                  return DropdownMenuItem(
                                    value: p.id,
                                    child: Text(
                                      '${p.name} (${vm.formatCurrency(p.price)})',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) =>
                                    vm.updateLineProduct(index, val ?? ''),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Counter Kuantitas Kustom Plus-Minus melingkar
                            _buildQtyCounter(index, line.quantity, vm, isDark),
                            const SizedBox(width: 8),

                            // Tombol Hapus item pesanan
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: Colors.red, size: 20),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.red.withOpacity(0.08),
                                padding: const EdgeInsets.all(8),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => vm.removeLineAt(index),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 24),

          Text(
            'Catatan Pesanan',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: vm.notesController,
            maxLines: 3,
            style: TextStyle(color: textColor, fontSize: 13.5),
            decoration: InputDecoration(
              hintText:
                  'Tuliskan catatan khusus menu (misal: pedas sedang, es batu dipisah)...',
              hintStyle: TextStyle(
                color: isDark ? Colors.grey[500] : const Color(0xFF94A3B8),
                fontSize: 13,
              ),
              filled: true,
              fillColor:
                  isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: primaryColor, width: 1.8),
              ),
            ),
          ),
          if (vm.creating) ...[
            const SizedBox(height: 16),
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              child: LinearProgressIndicator(
                color: Color(0xFF005F5A),
                backgroundColor: Color(0xFFE0F2F1),
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget _buildProductThumbnail(Product? product, bool isDark) {
    final imageUrl = product?.imageUrl;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141416) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFF2C2C30)
              : const Color(0xFFCBD5E1).withOpacity(0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: (imageUrl != null && imageUrl.isNotEmpty)
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.restaurant_menu_rounded,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
                size: 20,
              ),
            )
          : Icon(
              Icons.restaurant_menu_rounded,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
              size: 20,
            ),
    );
  }

  Widget _buildQtyCounter(int index, int qty, PesananProvider vm, bool isDark) {
    final primaryColor = const Color(0xFF005F5A);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141416) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C30) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed:
                qty > 1 ? () => vm.updateLineQuantity(index, qty - 1) : null,
            icon: const Icon(Icons.remove_rounded, size: 14),
            style: IconButton.styleFrom(
              padding: const EdgeInsets.all(8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            color: primaryColor,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              qty.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
          IconButton(
            onPressed: () => vm.updateLineQuantity(index, qty + 1),
            icon: const Icon(Icons.add_rounded, size: 14),
            style: IconButton.styleFrom(
              padding: const EdgeInsets.all(8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            color: primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySidebar(
    PesananProvider vm,
    int tax,
    int total,
    ThemeData theme,
    bool isDark,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    Color borderColor,
  ) {
    final primaryColor = const Color(0xFF005F5A);
    return Column(
      children: [
        // Premium Struk / Digital Receipt Style Sidebar Card
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Struk
              Padding(
                padding: const EdgeInsets.only(
                    left: 24, right: 24, top: 24, bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'STRUK PEMBELIAN',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Icon(Icons.receipt_long_rounded,
                        color: primaryColor, size: 16),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Divider(thickness: 1.2),
              ),

              // Rincian Nilai
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subtotal',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: subTextColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        )),
                    const SizedBox(height: 4),
                    Text(
                      vm.formatCurrency(vm.subtotal),
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 0),
                  ],
                ),
              ),

              // Garis Dashed Bergerigi khas struk belanja
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: List.generate(
                    40,
                    (index) => Expanded(
                      child: Container(
                        height: 1.5,
                        color:
                            index % 2 == 0 ? borderColor : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),

              // Rincian Total
              Padding(
                padding: const EdgeInsets.only(
                    left: 24, right: 24, top: 12, bottom: 24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Bayar',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontWeight: FontWeight.w900,
                            color: textColor,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          vm.formatCurrency(total),
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: primaryColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 19,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Tombol Buat Token bergradasi premium
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: vm.creating
                                ? [borderColor, borderColor]
                                : [
                                    const Color(0xFF005F5A),
                                    const Color(0xFF7DD6CE)
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            if (!vm.creating)
                              BoxShadow(
                                color:
                                    const Color(0xFF005F5A).withOpacity(0.24),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: vm.creating
                              ? null
                              : () async {
                                  try {
                                    await vm.createOrder(widget.userId);
                                    if (!context.mounted) return;
                                    _showSuccessOverlay(
                                      vm.token,
                                      theme,
                                      isDark,
                                      cardColor,
                                    );
                                  } catch (e) {
                                    _showErrorPopup(e.toString());
                                  }
                                },
                          icon: const Icon(Icons.token_rounded, size: 18),
                          label: Text(
                            vm.isAppendMode
                                ? 'Gabungkan ke Token'
                                : 'Buat Token Pesanan',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Glowing Neon Card untuk Token Aktif Terkini
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141A24) : const Color(0xFFF0F6FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF1E3A5F).withOpacity(0.5)
                  : const Color(0xFFD0E1FD),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 1, 82, 88)
                    .withOpacity(isDark ? 0.08 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: vm.token.isEmpty
                  ? null
                  : () {
                      Clipboard.setData(ClipboardData(text: vm.token));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Color(0xFF005F5A),
                          content: Text(
                            'Token berhasil disalin ke papan klip!',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'TOKEN AKTIF TERKINI',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            color: const Color.fromARGB(255, 1, 82, 88),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        if (vm.token.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.copy_all_rounded,
                              size: 14, color: Color(0xFF0071E3)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      vm.token.isEmpty ? 'BELUM ADA' : vm.token,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: vm.token.isEmpty
                            ? (isDark
                                ? Colors.grey.shade600
                                : const Color(0xFF94A3B8))
                            : const Color.fromARGB(255, 1, 82, 88),
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: vm.token.isEmpty ? 0 : 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vm.token.isEmpty
                          ? 'Klik tombol di atas untuk membuat token transaksi'
                          : 'Ketuk kotak ini untuk menyalin token',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: isDark
                            ? Colors.grey.shade500
                            : const Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
