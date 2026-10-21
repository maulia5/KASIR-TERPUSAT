import 'package:flutter/foundation.dart';
import '../models/kasir_models.dart';
import '../services/api_service.dart';

class DashboardKantinProvider extends ChangeNotifier {
  // State Data
  List<Map<String, dynamic>> myTokens = [];
  List<Map<String, dynamic>> latestProducts = [];
  List<Map<String, dynamic>> produkTerlaris = [];
  List<Map<String, dynamic>> statusStokList = [];
  Map<String, dynamic> _summary = {}; // Data dari /statistik/summary
  bool loading = true;
  bool _isDarkMode = false;
  bool _statusAktif = true;
  bool get isDarkMode => _isDarkMode;
  bool get statusAktif => _statusAktif;
  //Toggle Theme & Status
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleStatusAktif() {
    _statusAktif = !_statusAktif;
    notifyListeners();
  }

  int? currentUserId;

  /// Omset / pendapatan khusus kantin ini (Rp) — dihitung dinamis dari item yang sesuai milik kantin
  int get totalRevenueToday {
    int total = 0;
    if (currentUserId == null) return 0;
    for (var token in myTokens) {
      final statusStr = (token['status'] ??
              token['order_status'] ??
              token['status_text'] ??
              '')
          .toString()
          .toLowerCase();
      final bool isPaid = statusStr == 'paid' ||
          statusStr == 'selesai' ||
          statusStr == 'completed' ||
          statusStr == 'success' ||
          statusStr == '2' ||
          token['status'] == 2;
      if (isPaid) {
        final itemsList = token['items'] as List<dynamic>? ?? [];
        if (itemsList.isNotEmpty) {
          for (final item in itemsList) {
            if (item['user_id']?.toString() == currentUserId.toString()) {
              final qty =
                  int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
              final price = (item['price'] as num?)?.toInt() ??
                  int.tryParse(item['price']?.toString() ?? '') ??
                  (item['unit_price'] as num?)?.toInt() ??
                  0;
              total += qty * price;
            }
          }
        } else {
          // Fallback: Jika tidak ada items (transaksi lama/legacy), dan pembuatnya adalah kantin ini
          if (token['user_id']?.toString() == currentUserId.toString()) {
            final nominal = token['total'] ??
                token['harga'] ??
                token['nominal'] ??
                token['total_harga'] ??
                0;
            total += (nominal as num).toInt();
          }
        }
      }
    }
    return total;
  }

  /// Jumlah pesanan sukses khusus kantin ini — dihitung dinamis dari transaksi yang melibatkan kantin ini
  int get successOrderCount {
    int count = 0;
    if (currentUserId == null) return 0;
    for (var token in myTokens) {
      final statusStr = (token['status'] ??
              token['order_status'] ??
              token['status_text'] ??
              '')
          .toString()
          .toLowerCase();
      final bool isPaid = statusStr == 'paid' ||
          statusStr == 'selesai' ||
          statusStr == 'completed' ||
          statusStr == 'success' ||
          statusStr == '2' ||
          token['status'] == 2;
      if (isPaid) {
        final itemsList = token['items'] as List<dynamic>? ?? [];
        if (itemsList.isNotEmpty) {
          final hasOurItem = itemsList.any((item) =>
              item['user_id']?.toString() == currentUserId.toString());
          if (hasOurItem) {
            count++;
          }
        } else {
          if (token['user_id']?.toString() == currentUserId.toString()) {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// List produk milik kantin ini yang berada di bawah ambang batas minimum stok (Early Warning)
  List<Map<String, dynamic>> get lowStockProducts {
    return latestProducts.where((p) {
      final stock = (p['stock'] as num?)?.toInt() ?? 0;
      final minStock = (p['min_stock'] as num?)?.toInt() ?? 5;
      return stock <= minStock;
    }).toList();
  }

  /// Jumlah produk dengan stok menipis — dihitung dinamis dari produk milik kantin
  int get lowStockCount {
    final list = lowStockProducts;
    if (list.isNotEmpty) return list.length;
    final val = _summary['stok_menipis'] ??
        _summary['low_stock_count'] ??
        _summary['produk_stok_rendah'] ??
        _summary['stok_rendah'] ??
        _summary['low_stock'];
    if (val != null) return (val as num).toInt();
    return 0;
  }

  /// Total produk terdaftar — dari /statistik/summary
  int get totalProduk {
    final val = _summary['total_produk'] ??
        _summary['total_products'] ??
        _summary['jumlah_produk'];
    if (val != null) return (val as num).toInt();
    return latestProducts.length;
  }

  /// Total transaksi keseluruhan — dari /statistik/summary
  int get totalTransaksi {
    final val = _summary['total_transaksi'] ??
        _summary['total_transactions'] ??
        _summary['jumlah_transaksi'];
    if (val != null) return (val as num).toInt();
    return myTokens.length;
  }

  // ─── Load Data Dashboard ───────────────────────────────────────
  Future<void> loadDashboardData(int userId) async {
    currentUserId = userId;
    loading = true;
    notifyListeners();
    try {
      // 1. Load ringkasan statistik dari backend (omset, pesanan, stok)
      try {
        _summary = await ApiService.getDashboardSummary();
      } catch (_) {
        _summary = {}; // Tetap lanjut meski gagal
      }
      // 2. Load daftar transaksi, filter berdasarkan userId
      final rowsTransaksi = await ApiService.getTransaksiList();
      final my = rowsTransaksi.where((e) {
        if (e['user_id']?.toString() == userId.toString()) return true;
        final itemsList = e['items'] as List<dynamic>? ?? [];
        return itemsList
            .any((item) => item['user_id']?.toString() == userId.toString());
      }).toList();
      my.sort(
        (a, b) => (b['created_at'] ?? '').toString().compareTo(
              (a['created_at'] ?? '').toString(),
            ),
      );
      myTokens = my;
      // 3. Load produk terlaris (untuk tampilan grid produk)
      try {
        produkTerlaris = await ApiService.getProdukTerlaris();
      } catch (_) {
        produkTerlaris = [];
      }
      // 4. Load produk untuk tampilan "Produk Terbaru" (Filter berdasarkan userId kantin)
      final rowsProduk = await ApiService.getProduk();
      final myProducts = rowsProduk
          .where((item) => item['user_id']?.toString() == userId.toString())
          .toList();
      latestProducts = myProducts.map((item) {
        final imageRaw =
            item['image_url']?.toString() ?? item['gambar']?.toString();
        final imageUrl = (imageRaw == null || imageRaw.isEmpty)
            ? null
            : (imageRaw.startsWith('http')
                ? imageRaw
                : '${ApiService.publicBaseUrl}$imageRaw');
        final stock = (item['stock'] as num?)?.toInt() ??
            int.tryParse(item['stock']?.toString() ?? '') ??
            (item['stok'] as num?)?.toInt() ??
            int.tryParse(item['stok']?.toString() ?? '') ??
            0;
        final minStock = (item['min_stock'] as num?)?.toInt() ??
            int.tryParse(item['min_stock']?.toString() ?? '') ??
            5;
        return {
          'id': item['id']?.toString() ?? '',
          'code': item['code']?.toString() ?? '',
          'name': item['name']?.toString() ?? item['nama']?.toString() ?? '-',
          'price': (item['price'] as num?)?.toInt() ??
              int.tryParse(item['price']?.toString() ?? '') ??
              (item['harga'] as num?)?.toInt() ??
              int.tryParse(item['harga']?.toString() ?? '') ??
              0,
          'stock': stock,
          'min_stock': minStock,
          'is_low_stock': stock <= minStock,
          'is_out_of_stock': stock <= 0,
          'imageUrl': imageUrl,
        };
      }).toList();
      // 5. Load status stok untuk info tambahan
      try {
        statusStokList = await ApiService.getStatusStok();
      } catch (_) {
        statusStokList = [];
      }
      // 6. Load informasi disbursement & bagi hasil stan
      try {
        await loadStanDisbursementInfo(userId);
      } catch (_) {}
    } catch (e) {
      myTokens = [];
      latestProducts = [];
      _summary = {};
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Aksi cepat restock dari dasbor
  Future<bool> quickRestock(String productId, int additionalStock) async {
    try {
      await ApiService.quickRestock(productId, additionalStock);
      final idx = latestProducts.indexWhere((p) => p['id']?.toString() == productId.toString());
      if (idx != -1) {
        final currentStock = (latestProducts[idx]['stock'] as num?)?.toInt() ?? 0;
        final newStock = currentStock + additionalStock;
        final minStock = (latestProducts[idx]['min_stock'] as num?)?.toInt() ?? 5;
        latestProducts[idx]['stock'] = newStock;
        latestProducts[idx]['is_low_stock'] = newStock <= minStock;
        latestProducts[idx]['is_out_of_stock'] = newStock <= 0;
      }
      notifyListeners();
      if (currentUserId != null) {
        loadDashboardData(currentUserId!);
      }
      return true;
    } catch (e) {
      debugPrint('Error quickRestock: $e');
      return false;
    }
  }

  Map<String, dynamic> getTokenDetailsForCanteen(
      Map<String, dynamic> token, int canteenId) {
    final itemsList = token['items'] as List<dynamic>? ?? [];
    final canteenItems = itemsList.where((item) {
      final itemKantinId =
          int.tryParse((item['user_id'] ?? item['userId'] ?? '').toString()) ??
              0;
      return itemKantinId == canteenId;
    }).toList();

    int subtotal = 0;
    for (var item in canteenItems) {
      final price =
          int.tryParse((item['unit_price'] ?? item['price'] ?? 0).toString()) ??
              0;
      final qty =
          int.tryParse((item['quantity'] ?? item['qty'] ?? 1).toString()) ?? 0;
      subtotal += price * qty;
    }

    if (canteenItems.isEmpty &&
        token['user_id']?.toString() == canteenId.toString()) {
      final nominal = token['total'] ??
          token['harga'] ??
          token['nominal'] ??
          token['total_harga'] ??
          0;
      subtotal = (nominal as num).toInt();
    }

    return {
      'items': canteenItems,
      'subtotal': subtotal,
    };
  }

  Future<bool> addNewMenu({
    required String name,
    required int price,
    required int stock,
    required String imageUrl,
  }) async {
    try {
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Disbursement & Settlement State ──────────────────────────────
  Map<String, dynamic>? stanAccount;
  int unsettledGross = 0;
  int unsettledCommission = 0;
  int unsettledNet = 0;
  int disbursedGross = 0;
  int disbursedNet = 0;
  double commissionRate = 5.0;
  List<DisbursementRecord> stanDisbursementHistory = [];
  bool loadingDisbursement = false;

  Future<void> loadStanDisbursementInfo([int? userId]) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return;
    loadingDisbursement = true;
    notifyListeners();

    try {
      final data = await ApiService.getStanDisbursementDetail(uid);
      stanAccount = data['account'] as Map<String, dynamic>?;
      commissionRate = (data['account']?['commission_rate'] as num?)?.toDouble() ?? 5.0;

      final financials = data['financials'] as Map<String, dynamic>? ?? {};
      unsettledGross = ((financials['unsettled_gross'] as num?)?.toDouble() ?? 0.0).round();
      unsettledCommission = ((financials['unsettled_commission'] as num?)?.toDouble() ?? 0.0).round();
      unsettledNet = ((financials['unsettled_net'] as num?)?.toDouble() ?? 0.0).round();
      disbursedGross = ((financials['disbursed_gross'] as num?)?.toDouble() ?? 0.0).round();
      disbursedNet = ((financials['disbursed_net'] as num?)?.toDouble() ?? 0.0).round();

      final rawHistory = data['history'] as List<dynamic>? ?? [];
      stanDisbursementHistory = rawHistory
          .map((h) => DisbursementRecord.fromJson(h as Map<String, dynamic>))
          .toList();
    } catch (_) {
    } finally {
      loadingDisbursement = false;
      notifyListeners();
    }
  }

  Future<void> saveStanAccount(String bank, String num, String name, [double comm = 5.0]) async {
    if (currentUserId == null) return;
    await ApiService.saveDisbursementAccount(
      userId: currentUserId!,
      bankName: bank,
      accountNumber: num,
      accountName: name,
      commissionRate: comm,
    );
    await loadStanDisbursementInfo(currentUserId);
  }
}
