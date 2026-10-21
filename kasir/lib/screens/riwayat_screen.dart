import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kasir_models.dart';
import '../viewmodels/kasir_dashboard_provider.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final existing = context.findAncestorWidgetOfExactType<
        InheritedProvider<KasirDashboardProvider>>();
    if (existing != null) {
      return const _RiwayatView();
    }
    return ChangeNotifierProvider(
      create: (_) => KasirDashboardProvider(),
      child: const _RiwayatView(),
    );
  }
}

// INTERNAL VIEW
class _RiwayatView extends StatefulWidget {
  const _RiwayatView();
  @override
  State<_RiwayatView> createState() => _RiwayatViewState();
}

class _RiwayatViewState extends State<_RiwayatView> {
  // Colour tokens (dari AppColors terpusat)
  static const _primary = AppColors.primary;
  static const _background = AppColors.background;
  static const _surfaceLowest = AppColors.surfaceLowest;
  static const _surfaceLow = AppColors.surfaceLow;
  static const _onSurface = AppColors.textPrimary;
  static const _onSurfVar = AppColors.textSecondary;
  static const _outlineVar = AppColors.outline;
  static const _error = AppColors.error;

  String _search = '';
  String _filter = 'Semua'; // Semua | Selesai | Pending | Gagal
  String _methodFilter = 'Semua'; // Semua | Tunai | QRIS
  String _sortBy = 'Terbaru'; // Terbaru | Terlama | Tertinggi | Terendah
  final _searchCtrl = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<KasirDashboardProvider>();
      if (p.orders.isEmpty) p.loadTransactions();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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

  String _fmtDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  List<OrderItem> _applyFilters(List<OrderItem> all) {
    var list = all.where((o) {
      final q = _search.toLowerCase();
      final match = o.token.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.productName.toLowerCase().contains(q);
      if (!match) return false;
      switch (_filter) {
        case 'Selesai':
          if (o.status != OrderStatus.paid) return false;
          break;
        case 'Pending':
          if (o.status != OrderStatus.sent && o.status != OrderStatus.draft) return false;
          break;
        case 'Gagal':
          if (o.status != OrderStatus.failed) return false;
          break;
        default:
          break;
      }
      if (_methodFilter != 'Semua') {
        final m = o.paymentMethod.toLowerCase();
        if (_methodFilter == 'Tunai' && m != 'cash') return false;
        if (_methodFilter == 'QRIS' && m == 'cash') return false;
      }
      return true;
    }).toList();
    switch (_sortBy) {
      case 'Terlama':
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'Tertinggi':
        list.sort(
          (a, b) =>
              (b.unitPrice * b.quantity).compareTo(a.unitPrice * a.quantity),
        );
        break;
      case 'Terendah':
        list.sort(
          (a, b) =>
              (a.unitPrice * a.quantity).compareTo(b.unitPrice * b.quantity),
        );
        break;
      default:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(context),
      body: Consumer<KasirDashboardProvider>(
        builder: (ctx, provider, _) {
          if (provider.loadingTransactions && provider.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: _primary),
            );
          }
          final filtered = _applyFilters(provider.orders);
          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterBar(provider),
              _buildSummaryStrip(provider),
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmpty()
                    : ListView.separated(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) =>
                            _buildCard(filtered[i], provider),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // App bar
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _surfaceLowest,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: _onSurface,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Semua Riwayat Transaksi',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: _onSurface,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _outlineVar.withOpacity(0.4)),
      ),
      actions: [
        Consumer<KasirDashboardProvider>(
          builder: (_, provider, __) => IconButton(
            icon: provider.loadingTransactions
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: _primary,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh_rounded, color: _primary),
            onPressed: () => provider.loadTransactions(),
            tooltip: 'Refresh',
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // Search bar
  Widget _buildSearchBar() {
    return Container(
      color: _surfaceLowest,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _search = v.trim()),
        style: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 14,
          color: _onSurface,
        ),
        decoration: InputDecoration(
          hintText: 'Cari token, nama, atau produk…',
          hintStyle: const TextStyle(color: _onSurfVar, fontSize: 13),
          prefixIcon: const Icon(Icons.search, size: 20, color: _onSurfVar),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18, color: _onSurfVar),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _search = '');
                  },
                )
              : null,
          filled: true,
          fillColor: _surfaceLow,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // Filter + sort bar
  Widget _buildFilterBar(KasirDashboardProvider provider) {
    final filters = ['Semua', 'Selesai', 'Pending', 'Gagal'];
    final methodFilters = ['Semua', 'Tunai', 'QRIS'];
    return Container(
      color: _surfaceLowest,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              // Status filter chips
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filters.map((f) {
                      final isActive = _filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _filter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isActive ? _primary : _surfaceLow,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isActive
                                    ? _primary
                                    : _outlineVar.withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (isActive) ...[
                                  const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  '$f${_countByFilter(provider, f)}',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isActive ? Colors.white : _onSurfVar,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              // Sort dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: _surfaceLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _outlineVar.withOpacity(0.5)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    isDense: true,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      color: _onSurface,
                    ),
                    icon: const Icon(
                      Icons.unfold_more,
                      size: 16,
                      color: _onSurfVar,
                    ),
                    items: ['Terbaru', 'Terlama', 'Tertinggi', 'Terendah'].map((s) {
                      return DropdownMenuItem(value: s, child: Text(s));
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _sortBy = v);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Method filter row
          Row(
            children: [
              Text(
                'Metode:',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _onSurfVar.withOpacity(0.8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: methodFilters.map((mf) {
                      final isSelected = _methodFilter == mf;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => setState(() => _methodFilter = mf),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? _primary.withOpacity(0.12) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? _primary : _outlineVar.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              mf,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? _primary : _onSurfVar,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _countByFilter(KasirDashboardProvider provider, String filter) {
    int count;
    switch (filter) {
      case 'Selesai':
        count =
            provider.orders.where((o) => o.status == OrderStatus.paid).length;
        break;
      case 'Pending':
        count = provider.orders
            .where(
              (o) =>
                  o.status == OrderStatus.sent || o.status == OrderStatus.draft,
            )
            .length;
        break;
      case 'Gagal':
        count =
            provider.orders.where((o) => o.status == OrderStatus.failed).length;
        break;
      default:
        count = provider.orders.length;
    }
    return count > 0 ? ' ($count)' : '';
  }

  // Summary strip
  Widget _buildSummaryStrip(KasirDashboardProvider provider) {
    final paid =
        provider.orders.where((o) => o.status == OrderStatus.paid).toList();
    final revenue = paid.fold<int>(0, (s, o) => s + (o.unitPrice * o.quantity));
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, const Color(0xFF0D7A74)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _strip('Total', '${provider.orders.length}', 'transaksi'),
          _stripDivider(),
          _strip('Terbayar', '${paid.length}', 'selesai'),
          _stripDivider(),
          _strip('Pendapatan', _rp(revenue), ''),
        ],
      ),
    );
  }

  Widget _strip(String label, String value, String unit) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              color: Colors.white60,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (unit.isNotEmpty)
            Text(
              unit,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 10,
                color: Colors.white60,
              ),
            ),
        ],
      ),
    );
  }

  Widget _stripDivider() => Container(
        width: 1,
        height: 32,
        color: Colors.white24,
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
  // Transaction card
  Widget _buildCard(OrderItem order, KasirDashboardProvider provider) {
    final isPending =
        order.status == OrderStatus.sent || order.status == OrderStatus.draft;
    final isPaid = order.status == OrderStatus.paid;
    final isFailed = order.status == OrderStatus.failed;
    final total = order.unitPrice * order.quantity;
    Color badgeBg, badgeFg;
    String badgeLabel;
    IconData statusIcon;
    if (isPaid) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeFg = const Color(0xFF15803D);
      badgeLabel = 'Selesai';
      statusIcon = Icons.check_circle_rounded;
    } else if (isFailed) {
      badgeBg = const Color(0xFFFFE4E6);
      badgeFg = const Color(0xFFBE123C);
      badgeLabel = 'Gagal';
      statusIcon = Icons.cancel_rounded;
    } else {
      badgeBg = const Color(0xFFFFF7ED);
      badgeFg = const Color(0xFFC2410C);
      badgeLabel = 'Pending';
      statusIcon = Icons.schedule_rounded;
    }
    return Container(
      decoration: BoxDecoration(
        color: _surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _outlineVar.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showDetail(order),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Top row: token + badge
                Row(
                  children: [
                    // Status icon circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(statusIcon, size: 22, color: badgeFg),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.token,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isPending ? _error : _onSurface,
                            ),
                          ),
                          Text(
                            _fmtDate(order.createdAt),
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              color: _onSurfVar,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Payment Method Badge
                    _buildPaymentMethodBadge(order.paymentMethod),
                    const SizedBox(width: 6),
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: _outlineVar.withOpacity(0.3), height: 1),
                const SizedBox(height: 12),
                // Middle: customer & product
                Row(
                  children: [
                    _infoChip(Icons.person_outline, order.customerName),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _infoChip(
                        Icons.fastfood_outlined,
                        '${order.productName} ×${order.quantity}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Bottom: total + action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            color: _onSurfVar,
                          ),
                        ),
                        Text(
                          _rp(total),
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _onSurface,
                          ),
                        ),
                      ],
                    ),
                    if (isPending)
                      _PayNowBtn(onTap: () => _handlePay(order, provider))
                    else
                      TextButton.icon(
                        onPressed: () => _showDetail(order),
                        style: TextButton.styleFrom(
                          foregroundColor: _primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: _primary, width: 1),
                          ),
                        ),
                        icon: const Icon(Icons.info_outline, size: 16),
                        label: const Text(
                          'Detail',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: _onSurfVar),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              color: _onSurfVar,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Empty state
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 72,
            color: _onSurfVar.withOpacity(0.25),
          ),
          const SizedBox(height: 16),
          Text(
            _search.isNotEmpty
                ? 'Tidak ada hasil untuk "$_search"'
                : 'Belum ada transaksi.',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15,
              color: _onSurfVar,
            ),
            textAlign: TextAlign.center,
          ),
          if (_filter != 'Semua') ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() => _filter = 'Semua'),
              child: const Text(
                'Tampilkan semua',
                style: TextStyle(
                  color: _primary,
                  fontFamily: 'PlusJakartaSans',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentMethodBadge(String method) {
    final m = method.toLowerCase();
    Color bg, fg;
    String label;
    IconData icon;

    if (m == 'qris') {
      bg = const Color(0xFFFFE4E6);
      fg = const Color(0xFFE11D48);
      label = 'QRIS';
      icon = Icons.qr_code_2_rounded;
    } else if (m == 'gopay') {
      bg = const Color(0xFFE0F7FA);
      fg = const Color(0xFF0097A7);
      label = 'GoPay';
      icon = Icons.account_balance_wallet_rounded;
    } else if (m == 'ovo') {
      bg = const Color(0xFFEDE7F6);
      fg = const Color(0xFF5E35B1);
      label = 'OVO';
      icon = Icons.donut_small_rounded;
    } else if (m == 'dana') {
      bg = const Color(0xFFE3F2FD);
      fg = const Color(0xFF1976D2);
      label = 'DANA';
      icon = Icons.shield_rounded;
    } else if (m == 'shopeepay') {
      bg = const Color(0xFFFBE9E7);
      fg = const Color(0xFFD84315);
      label = 'ShopeePay';
      icon = Icons.shopping_bag_rounded;
    } else {
      bg = const Color(0xFFF1F5F9);
      fg = const Color(0xFF475569);
      label = 'Tunai';
      icon = Icons.payments_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // Detail dialog
  void _showDetail(OrderItem order) {
    final provider = context.read<KasirDashboardProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(
        order: order,
        rp: _rp,
        fmtDate: _fmtDate,
        kantinList: provider.kantinList,
      ),
    );
  }

  // Pay action
  Future<void> _handlePay(
    OrderItem order,
    KasirDashboardProvider provider,
  ) async {
    final payResult = await showDialog<dynamic>(
      context: context,
      builder: (_) => _PayConfirmDialog(
        order: order,
        rp: _rp,
        kantinList: provider.kantinList,
      ),
    );
    if (payResult == null) return;
    String method = 'cash';
    String? ref;
    if (payResult is Map) {
      if (payResult['paid'] != true) return;
      method = payResult['method']?.toString() ?? 'cash';
      ref = payResult['reference']?.toString();
    } else if (payResult != true) {
      return;
    }

    try {
      await ApiService.bayar(order.id, paymentMethod: method, paymentReference: ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pembayaran ${order.token} via ${method.toUpperCase()} berhasil!'),
          backgroundColor: _primary,
        ),
      );
      await provider.loadTransactions();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: _error),
      );
    }
  }
}

// ANIMATED PAY NOW BUTTON
class _PayNowBtn extends StatefulWidget {
  final VoidCallback onTap;
  const _PayNowBtn({required this.onTap});
  @override
  State<_PayNowBtn> createState() => _PayNowBtnState();
}

class _PayNowBtnState extends State<_PayNowBtn>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  late final _scale = Tween(begin: 1.0, end: 0.93).animate(_ctrl);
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF005F5A),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF005F5A).withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payments_rounded, size: 16, color: Colors.white),
              SizedBox(width: 6),
              Text(
                'Bayar Sekarang',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// DETAIL BOTTOM SHEET
class _DetailSheet extends StatelessWidget {
  final OrderItem order;
  final String Function(num) rp;
  final String Function(DateTime) fmtDate;
  final List<Map<String, dynamic>> kantinList;
  const _DetailSheet({
    required this.order,
    required this.rp,
    required this.fmtDate,
    required this.kantinList,
  });
  @override
  Widget build(BuildContext context) {
    final isPaid = order.status == OrderStatus.paid;
    final isFailed = order.status == OrderStatus.failed;
    Color badgeBg, badgeFg;
    String badgeLabel;
    if (isPaid) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeFg = const Color(0xFF15803D);
      badgeLabel = 'Selesai';
    } else if (isFailed) {
      badgeBg = const Color(0xFFFFE4E6);
      badgeFg = const Color(0xFFBE123C);
      badgeLabel = 'Gagal';
    } else {
      badgeBg = const Color(0xFFFFF7ED);
      badgeFg = const Color(0xFFC2410C);
      badgeLabel = 'Pending';
    }
    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFBDC9C7),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 20),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isPaid
                        ? Icons.check_circle_rounded
                        : isFailed
                            ? Icons.cancel_rounded
                            : Icons.schedule_rounded,
                    size: 26,
                    color: badgeFg,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.token,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0B1C30),
                        ),
                      ),
                      Text(
                        fmtDate(order.createdAt),
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12,
                          color: Color(0xFF3E4948),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFEFF4FF)),
          const SizedBox(height: 16),
          // Detail rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFBDC9C7).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  _row('Pelanggan', order.customerName, Icons.person_outline),

                  Builder(builder: (context) {
                    final Map<int, List<dynamic>> grouped = {};
                    if (order.items != null && order.items!.isNotEmpty) {
                      for (final it in order.items!) {
                        final int canteenId =
                            (it['user_id'] as num?)?.toInt() ??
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
                      children: [
                        ...grouped.entries.map((entry) {
                          final canteenId = entry.key;
                          final items = entry.value;
                          final canteen = kantinList.firstWhere(
                            (k) =>
                                k['id'] == canteenId ||
                                k['id']?.toString() == canteenId.toString(),
                            orElse: () => <String, dynamic>{},
                          );
                          final canteenName = canteen['name'] ??
                              canteen['username'] ??
                              'Kantin';
                          final canteenHeader = canteenName;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: Text(
                                  canteenHeader.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF005F5A),
                                    fontFamily: 'PlusJakartaSans',
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ...items.map((it) {
                                final name =
                                    it['product_name'] ?? it['name'] ?? 'Menu';
                                final qty = it['quantity'] ?? it['qty'] ?? 1;
                                final price =
                                    it['unit_price'] ?? it['price'] ?? 0;
                                return Column(
                                  children: [
                                    _row(name, '$qty × ${rp(price)}',
                                        Icons.fastfood_outlined),
                                    _divider(),
                                  ],
                                );
                              }),
                            ],
                          );
                        }),
                      ],
                    );
                  }),
                  if (order.notes.isNotEmpty) ...[
                    _row('Catatan', order.notes, Icons.notes_rounded),
                    _divider(),
                  ],
                  _row('Metode Bayar', order.paymentMethod.toUpperCase(), Icons.account_balance_wallet_outlined),
                  _divider(),
                  if (order.paymentReference != null && order.paymentReference!.isNotEmpty) ...[
                    _row('Ref ID', order.paymentReference!, Icons.tag_rounded),
                    _divider(),
                  ],
                  // Total (highlighted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005F5A).withOpacity(0.06),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payments_rounded,
                          size: 18,
                          color: Color(0xFF005F5A),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF005F5A),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          rp(order.total),
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF005F5A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF005F5A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Tutup',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 17, color: const Color(0xFF3E4948)),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                color: Color(0xFF3E4948),
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0B1C30),
              ),
            ),
          ],
        ),
      );
  Widget _divider() => const Divider(
        height: 1,
        indent: 16,
        endIndent: 16,
        color: Color(0xFFEFF4FF),
      );
}

// PAY CONFIRM DIALOG
class _PayConfirmDialog extends StatefulWidget {
  final OrderItem order;
  final String Function(num) rp;
  final List<Map<String, dynamic>> kantinList;
  const _PayConfirmDialog({
    required this.order,
    required this.rp,
    required this.kantinList,
  });

  @override
  State<_PayConfirmDialog> createState() => _PayConfirmDialogState();
}

class _PayConfirmDialogState extends State<_PayConfirmDialog> {
  String _selectedMethod = 'cash'; // 'cash', 'qris'

  @override
  void initState() {
    super.initState();
    final defaultMethod = widget.order.paymentMethod.toLowerCase();
    if (defaultMethod == 'qris') {
      _selectedMethod = 'qris';
    } else {
      _selectedMethod = 'cash';
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF005F5A);
    const onSurf = Color(0xFF0B1C30);
    const onSurfVar = Color(0xFF3E4948);
    final order = widget.order;
    final total = order.total > 0 ? order.total : (order.unitPrice * order.quantity);

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Konfirmasi Pembayaran',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.bold,
          color: onSurf,
          fontSize: 18,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _r('Token', order.token),
                  _r('Pelanggan', order.customerName),
                  Builder(builder: (context) {
                    final canteen = widget.kantinList.firstWhere(
                      (k) =>
                          k['id'] == order.userId ||
                          k['id']?.toString() == order.userId.toString(),
                      orElse: () => <String, dynamic>{},
                    );
                    final canteenName =
                        canteen['name'] ?? canteen['username'] ?? '';
                    final canteenCode = canteen['username'] ?? '';
                    final displayName = canteenName.isNotEmpty
                        ? (canteenCode.isNotEmpty
                            ? '${order.productName} ($canteenName [$canteenCode])'
                            : '${order.productName} ($canteenName)')
                        : order.productName;
                    return _r('Produk', '$displayName ×${order.quantity}');
                  }),
                  const Divider(color: Color(0xFFBDC9C7), height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.w700,
                          color: onSurf,
                        ),
                      ),
                      Text(
                        widget.rp(total),
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            const Text(
              'Pilih Metode Pembayaran:',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: onSurfVar,
              ),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildMethodChip('cash', 'Tunai', Icons.payments_outlined, primary),
                _buildMethodChip('qris', 'QRIS', Icons.qr_code_2_rounded, const Color(0xFFE11D48)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Batal', style: TextStyle(color: onSurfVar)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed: () => Navigator.pop(context, {
            'paid': true,
            'method': _selectedMethod,
          }),
          child: Text(
            'Bayar (${_selectedMethod.toUpperCase()})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildMethodChip(String id, String label, IconData icon, Color color) {
    final isSelected = _selectedMethod == id;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = id),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.12) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFCBD5E1),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? color : const Color(0xFF64748B)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? color : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _r(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              child: Text(
                k,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: Color(0xFF3E4948),
                ),
              ),
            ),
            const Text(
              ': ',
              style: TextStyle(fontSize: 12, color: Color(0xFF3E4948)),
            ),
            Expanded(
              child: Text(
                v,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0B1C30),
                ),
              ),
            ),
          ],
        ),
      );
}
