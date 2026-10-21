import 'package:flutter/material.dart';

import '../models/kasir_models.dart';
import '../services/api_service.dart';

class KasirDashboardProvider extends ChangeNotifier {
  final List<OrderItem> orders = [];
  final List<Product> products = [];
  final Set<String> selectedOrderIds = <String>{};

  final TextEditingController tokenSearchController = TextEditingController();
  String tokenQuery = '';

  bool loadingTransactions = true;
  bool loadingProducts = true;
  bool loadingUsers = true;
  int totalKantin = 0;

  KasirDashboardProvider() {
    tokenSearchController.addListener(() {
      final next = tokenSearchController.text.trim().toUpperCase();
      if (next == tokenQuery) {
        return;
      }

      tokenQuery = next;
      notifyListeners();
    });
  }

  Future<void> loadTransactions() async {
    loadingTransactions = true;
    notifyListeners();

    try {
      final rows = await ApiService.getTransaksiList();

      final loaded = rows.map((item) {
        return OrderItem.fromJson(item);
      }).toList();

      orders
        ..clear()
        ..addAll(loaded);
    } finally {
      loadingTransactions = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts() async {
    loadingProducts = true;
    notifyListeners();

    try {
      final rows = await ApiService.getProduk();

      final loaded = rows.map((item) {
        final imageRaw = item['image_url']?.toString() ?? item['gambar']?.toString();
        final imageUrl = (imageRaw == null || imageRaw.isEmpty)
            ? null
            : (imageRaw.startsWith('http') ? imageRaw : '${ApiService.publicBaseUrl}$imageRaw');

        final int? uid = (item['user_id'] as num?)?.toInt() ?? int.tryParse(item['user_id']?.toString() ?? '');
        return Product(
          id: item['id'].toString(),
          name: item['name']?.toString() ?? item['nama']?.toString() ?? '-',
          price: (item['price'] as num?)?.toInt() ?? int.tryParse(item['price']?.toString() ?? '') ?? (item['harga'] as num?)?.toInt() ?? int.tryParse(item['harga']?.toString() ?? '') ?? 0,
          stock: (item['stock'] as num?)?.toInt() ?? int.tryParse(item['stock']?.toString() ?? '') ?? (item['stok'] as num?)?.toInt() ?? int.tryParse(item['stok']?.toString() ?? '') ?? 0,
          imageUrl: imageUrl,
          userId: uid,
        );
      }).toList();

      products
        ..clear()
        ..addAll(loaded);
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  final List<Map<String, dynamic>> kantinList = [];

  Future<void> loadUsers() async {
    loadingUsers = true;
    notifyListeners();

    try {
      final rows = await ApiService.getUsers();
      final filteredKantin = rows.where((item) => item['role']?.toString().toLowerCase() == 'kantin').toList();
      
      kantinList
        ..clear()
        ..addAll(filteredKantin);
        
      totalKantin = filteredKantin.length;
    } finally {
      loadingUsers = false;
      notifyListeners();
    }
  }

  List<Product> get featuredProducts {
    return products.take(6).toList(growable: false);
  }

  int get totalProduk => products.length;



  String _statusToApiValue(OrderStatus status) {
    return switch (status) {
      OrderStatus.draft => 'draft',
      OrderStatus.sent => 'sent',
      OrderStatus.paid => 'paid',
      OrderStatus.failed => 'failed',
    };
  }

  Future<void> confirmTransaction(OrderStatus status) async {
    final selected = orders.where((o) => selectedOrderIds.contains(o.id));
    if (selected.isEmpty) throw Exception('Pilih transaksi dulu.');

    await Future.wait(selected.map((o) => ApiService.updateTransaksiStatus(o.id, _statusToApiValue(status))));

    selectedOrderIds.clear();
    await loadTransactions();
  }

  void toggleSelection(String id, bool selected) {
    if (selected) {
      selectedOrderIds.add(id);
    } else {
      selectedOrderIds.remove(id);
    }

    notifyListeners();
  }

  int itemLimit = 10; // Default menampilkan 10 transaksi pertama

  void setItemLimit(int limit) {
    itemLimit = limit;
    notifyListeners();
  }

  List<OrderItem> get filteredOrders {
    List<OrderItem> list = orders;
    if (tokenQuery.isNotEmpty) {
      list = orders.where((o) => o.token.toUpperCase().contains(tokenQuery) || o.customerName.toUpperCase().contains(tokenQuery)).toList();
    }
    
    if (itemLimit > 0 && list.length > itemLimit) {
      return list.take(itemLimit).toList();
    }
    return list;
  }

  String formatCurrency(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);

      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  int get grandTotalOmzet {
    int total = 0;
    for (var o in orders) {
      if (o.status == OrderStatus.paid) {
        total += o.total;
      }
    }
    return total;
  }

  Map<String, dynamic> getKantinPerformance(int kantinId) {
    int realOmzet = 0;
    int realTxCount = 0;

    for (var o in orders) {
      bool hasItemForKantin = false;
      int kantinItemsTotal = 0;

      if (o.items != null && o.items!.isNotEmpty) {
        for (var item in o.items!) {
          final itemKantinId = int.tryParse((item['user_id'] ?? item['userId'] ?? '').toString()) ?? 0;
          if (itemKantinId == kantinId) {
            hasItemForKantin = true;
            final price = int.tryParse((item['unit_price'] ?? item['price'] ?? 0).toString()) ?? 0;
            final qty = int.tryParse((item['quantity'] ?? item['qty'] ?? 1).toString()) ?? 0;
            kantinItemsTotal += price * qty;
          }
        }
      } else {
        if (o.userId == kantinId) {
          hasItemForKantin = true;
          kantinItemsTotal = o.total;
        }
      }

      if (hasItemForKantin) {
        realTxCount++;
        if (o.status == OrderStatus.paid) {
          realOmzet += kantinItemsTotal;
        }
      }
    }

    return {
      'realOmzet': realOmzet,
      'realTxCount': realTxCount,
    };
  }

  // ==========================================
  // DISBURSEMENT & AUTO-SETTLEMENT STATE
  // ==========================================
  ReconciliationSummary? reconciliation;
  final List<StanSettlementItem> stanSettlements = [];
  final List<DisbursementRecord> disbursementHistory = [];
  bool loadingDisbursement = false;
  String? disbursementError;

  Future<void> loadDisbursementData() async {
    loadingDisbursement = true;
    disbursementError = null;
    notifyListeners();

    try {
      final rec = await ApiService.getReconciliationSummary();
      final history = await ApiService.getDisbursementHistory();

      reconciliation = rec;
      stanSettlements
        ..clear()
        ..addAll(rec.stans);
      disbursementHistory
        ..clear()
        ..addAll(history);
    } catch (e) {
      disbursementError = e.toString();
    } finally {
      loadingDisbursement = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> disburseStan(
    int stanId, {
    String? ref,
    String? method,
    String? notes,
    int? disbursedBy,
  }) async {
    final res = await ApiService.processDisbursement(
      stanId: stanId,
      paymentReference: ref,
      transferMethod: method,
      notes: notes,
      disbursedBy: disbursedBy,
    );
    await loadDisbursementData();
    return res;
  }

  Future<Map<String, dynamic>> disburseAllStans({
    String? ref,
    String? method,
    String? notes,
    int? disbursedBy,
  }) async {
    final res = await ApiService.processDisbursement(
      stanId: 'all',
      isBatch: true,
      paymentReference: ref,
      transferMethod: method,
      notes: notes,
      disbursedBy: disbursedBy,
    );
    await loadDisbursementData();
    return res;
  }

  Future<void> updateStanAccount(
    int stanId,
    String bank,
    String num,
    String name,
    double comm,
  ) async {
    await ApiService.saveDisbursementAccount(
      userId: stanId,
      bankName: bank,
      accountNumber: num,
      accountName: name,
      commissionRate: comm,
    );
    await loadDisbursementData();
  }

  @override
  void dispose() {
    tokenSearchController.dispose();
    super.dispose();
  }
}
