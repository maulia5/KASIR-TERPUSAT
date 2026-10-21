import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/kasir_models.dart';
import '../services/api_service.dart';

class LineItem {
  String productId;
  int quantity;

  LineItem({required this.productId, required this.quantity});
}

class PesananProvider extends ChangeNotifier {
  final List<Product> products = [];
  final List<OrderItem> orders = [];

  final TextEditingController customerController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final List<LineItem> lines = [];

  bool loadingProducts = true;
  String? productError;
  String token = '';
  bool creating = false;
  String? errorMessage;
  String paymentMethod = 'cash'; // 'cash', 'qris', 'gopay', 'ovo', 'dana', 'shopeepay'

  void setPaymentMethod(String method) {
    paymentMethod = method;
    notifyListeners();
  }

  // Mengitung subtotal secara reaktif langsung di dalam provider
  int get subtotal {
    return lines.fold<int>(0, (sum, line) {
      final product = products.firstWhere(
        (item) => item.id == line.productId,
        orElse: () => Product(id: '', name: '', price: 0, stock: 0),
      );
      return sum + (product.price * line.quantity);
    });
  }

  void applyExistingTransaction(Map<String, dynamic>? txn) {
    if (txn == null) return;
    token = txn['transaction_number']?.toString() ??
        txn['no_transaksi']?.toString() ??
        '';
    customerController.text = txn['customer_name']?.toString() ?? '';
    notesController.text = txn['notes']?.toString() ?? '';

    final itemsJson = txn['items_json'] ?? txn['items'];
    if (itemsJson == null) return;

    try {
      final parsed = itemsJson is String
          ? (itemsJson.isNotEmpty
              ? (jsonDecode(itemsJson) as List<dynamic>)
              : [])
          : (itemsJson as List<dynamic>);
      lines.clear();
      for (final it in parsed) {
        final pid = it['product_id']?.toString() ?? '';
        final qty = (it['quantity'] is int)
            ? it['quantity'] as int
            : int.tryParse(it['quantity']?.toString() ?? '') ?? 1;
        if (pid.isEmpty) continue;
        lines.add(LineItem(productId: pid, quantity: qty));
      }
    } catch (_) {}

    notifyListeners();
  }

  Future<void> loadProducts([int? userId]) async {
    loadingProducts = true;
    productError = null;
    notifyListeners();

    try {
      final rows = await ApiService.getProduk();
      var loaded = rows.map((item) {
        final int? pUid = (item['user_id'] as num?)?.toInt() ??
            int.tryParse(item['user_id']?.toString() ?? '');
        return Product(
          id: item['id'].toString(),
          name: item['name']?.toString() ?? item['nama']?.toString() ?? '-',
          price: (item['price'] as num?)?.toInt() ??
              int.tryParse(item['price']?.toString() ?? '') ??
              (item['harga'] as num?)?.toInt() ??
              int.tryParse(item['harga']?.toString() ?? '') ??
              0,
          stock: (item['stock'] as num?)?.toInt() ??
              int.tryParse(item['stock']?.toString() ?? '') ??
              (item['stok'] as num?)?.toInt() ??
              int.tryParse(item['stok']?.toString() ?? '') ??
              0,
          userId: pUid,
        );
      }).toList();

      if (userId != null) {
        loaded = loaded.where((p) => p.userId == userId).toList();
      }

      products
        ..clear()
        ..addAll(loaded);
    } catch (e) {
      productError = e.toString();
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions() async {
    try {
      final rows = await ApiService.getTransaksiList();
      final loaded = rows.map((item) {
        final quantity = (item['quantity'] as num?)?.toInt() ??
            int.tryParse(item['quantity']?.toString() ?? '') ??
            0;
        final unitPrice = (item['unit_price'] as num?)?.toInt() ??
            int.tryParse(item['unit_price']?.toString() ?? '') ??
            0;
        final createdAt =
            DateTime.tryParse(item['created_at']?.toString() ?? '') ??
                DateTime.now();

        OrderStatus status;
        switch ((item['status'] ?? '').toString().toLowerCase()) {
          case 'sent':
            status = OrderStatus.sent;
            break;
          case 'paid':
            status = OrderStatus.paid;
            break;
          case 'failed':
            status = OrderStatus.failed;
            break;
          default:
            status = OrderStatus.draft;
        }

        return OrderItem(
          id: item['id'].toString(),
          token: item['transaction_number']?.toString() ??
              item['no_transaksi']?.toString() ??
              '-',
          customerName: item['customer_name']?.toString() ?? '-',
          productName: item['product_name']?.toString() ?? '-',
          quantity: quantity,
          unitPrice: unitPrice,
          notes: item['notes']?.toString() ?? '',
          createdAt: createdAt,
          status: status,
        );
      }).toList(growable: false);

      orders
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    } catch (_) {}
  }

  String formatCurrency(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      final remaining = digits.length - index;
      buffer.write(digits[index]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
    }
    return value < 0 ? '-Rp$buffer' : 'Rp$buffer';
  }

  bool isAppendMode = false;
  String existingToken = '';
  bool verifyingToken = false;
  String? tokenVerificationError;

  void setAppendMode(bool value) {
    isAppendMode = value;
    if (!value) {
      existingToken = '';
      tokenVerificationError = null;
      customerController.clear();
    }
    notifyListeners();
  }

  Future<bool> verifyExistingToken(String tokenCode) async {
    final cleanedToken = tokenCode.trim().toUpperCase();
    if (cleanedToken.isEmpty) {
      tokenVerificationError = 'Token tidak boleh kosong';
      notifyListeners();
      return false;
    }
    verifyingToken = true;
    tokenVerificationError = null;
    notifyListeners();

    try {
      final txn = await ApiService.getTransaksi(cleanedToken);
      final rawTx = txn['raw'] as Map<String, dynamic>?;
      if (rawTx != null) {
        final custName = rawTx['customer_name']?.toString() ?? '';
        customerController.text = custName;
        existingToken = cleanedToken;
        tokenVerificationError = null;
        verifyingToken = false;
        notifyListeners();
        return true;
      } else {
        tokenVerificationError = 'Transaksi tidak ditemukan';
      }
    } catch (e) {
      tokenVerificationError = 'Gagal memverifikasi: ${e.toString()}';
    }

    verifyingToken = false;
    notifyListeners();
    return false;
  }

  Future<void> createOrder(int userId) async {
    final customerName = customerController.text.trim();
    final notes = notesController.text.trim();

    if (customerName.isEmpty || lines.isEmpty) {
      throw Exception('Nama pelanggan dan minimal satu item wajib diisi.');
    }

    if (isAppendMode && existingToken.isEmpty) {
      throw Exception(
          'Silakan verifikasi token terlebih dahulu untuk menggabungkan pesanan.');
    }

    creating = true;
    errorMessage = null;
    notifyListeners();

    final itemsPayload = <Map<String, dynamic>>[];
    int totalItemCount = 0;
    double calculatedSubtotal = 0;

    for (final line in lines) {
      final product = products.firstWhere(
        (p) => p.id == line.productId,
        orElse: () => Product(id: '', name: '', price: 0, stock: 0),
      );
      if (product.id.isEmpty) continue;
      if (line.quantity <= 0) {
        throw Exception('Jumlah item harus lebih dari 0.');
      }
      if (line.quantity > product.stock) {
        throw Exception('Stok ${product.name} tidak mencukupi.');
      }

      totalItemCount += line.quantity;
      calculatedSubtotal += product.price * line.quantity;

      itemsPayload.add({
        'product_id': product.id,
        'product_name': product.name,
        'quantity': line.quantity,
        'unit_price': product.price,
        'line_total': product.price * line.quantity,
      });
    }

    try {
      await Future.wait(
        itemsPayload.map((it) {
          final productId = it['product_id']?.toString() ?? '';
          final qty = int.tryParse(it['quantity']?.toString() ?? '') ?? 0;
          final prod = products.firstWhere(
            (p) => p.id == productId,
            orElse: () => Product(id: '', name: '', price: 0, stock: 0),
          );
          if (prod.id.isEmpty) return Future.value();
          return ApiService.updateProduk(productId, stock: prod.stock - qty);
        }),
      );

      if (isAppendMode) {
        await ApiService.appendTransaksiItems(
          token: existingToken,
          items: itemsPayload,
        );
        token = existingToken;
      } else {
        final createdToken = await ApiService.createTransaksi(
          userId: userId,
          customerName: customerName,
          productName: itemsPayload.length == 1
              ? itemsPayload.first['product_name']
              : 'Multiple items',
          quantity: totalItemCount,
          unitPrice: itemsPayload.length == 1
              ? (itemsPayload.first['unit_price'] as num).toInt()
              : 0,
          totalItem: totalItemCount,
          subtotal: calculatedSubtotal,
          total: calculatedSubtotal,
          paymentMethod: paymentMethod,
          notes: notes,
          status: 'sent',
          items: itemsPayload,
        );
        token = createdToken;
      }

      await loadProducts();
      await loadTransactions();

      customerController.clear();
      notesController.clear();
      lines.clear();
      isAppendMode = false;
      existingToken = '';

      creating = false;
      notifyListeners();
    } catch (e) {
      creating = false;
      errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void addLine() {
    if (products.isEmpty) return;
    lines.add(LineItem(productId: products.first.id, quantity: 1));
    notifyListeners();
  }

  void removeLineAt(int index) {
    if (index < 0 || index >= lines.length) return;
    lines.removeAt(index);
    notifyListeners();
  }

  void updateLineProduct(int index, String productId) {
    if (index < 0 || index >= lines.length) return;
    lines[index].productId = productId;
    notifyListeners();
  }

  void updateLineQuantity(int index, int quantity) {
    if (index < 0 || index >= lines.length) return;
    lines[index].quantity = quantity;
    notifyListeners();
  }

  @override
  void dispose() {
    customerController.dispose();
    notesController.dispose();
    super.dispose();
  }
}
