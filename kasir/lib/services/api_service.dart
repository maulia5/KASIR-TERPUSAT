import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kasir_models.dart';

class ApiService {
  static String? _customBaseUrl;

  static Future<void> loadCustomBaseUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _customBaseUrl = prefs.getString('custom_base_url');
    } catch (_) {}
  }

  static Future<void> setCustomBaseUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (url.trim().isEmpty) {
        await prefs.remove('custom_base_url');
        _customBaseUrl = null;
      } else {
        String cleanUrl = url.trim();
        if (!cleanUrl.startsWith('http://') &&
            !cleanUrl.startsWith('https://')) {
          cleanUrl = 'http://$cleanUrl';
        }
        if (!cleanUrl.endsWith('/api')) {
          if (cleanUrl.endsWith('/')) {
            cleanUrl = '${cleanUrl}api';
          } else {
            cleanUrl = '$cleanUrl/api';
          }
        }
        await prefs.setString('custom_base_url', cleanUrl);
        _customBaseUrl = cleanUrl;
      }
    } catch (_) {}
  }

  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api';
    }

    return 'http://localhost:3000/api';
  }

  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static Map<String, dynamic> _safeParseJson(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    } catch (_) {
      if (response.statusCode == 404) {
        throw Exception('Layanan tidak ditemukan (404). Silakan restart backend server.');
      } else if (response.statusCode >= 500) {
        throw Exception('Terjadi kesalahan pada server backend (' + response.statusCode.toString() + ').');
      }
      throw Exception('Format respon server tidak valid (' + response.statusCode.toString() + ').');
    }
  }

  static String get publicBaseUrl {
    return baseUrl.endsWith('/api')
        ? baseUrl.substring(0, baseUrl.length - 4)
        : baseUrl;
  }

  static Future<http.Response> _sendMultipart(
    String method,
    String path, {
    required Map<String, String> fields,
    XFile? imageFile,
  }) async {
    final request = http.MultipartRequest(method, _uri(path));
    request.fields.addAll(fields);

    if (imageFile != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          await imageFile.readAsBytes(),
          filename: imageFile.name,
        ),
      );
    }

    final streamed = await request.send();
    return http.Response.fromStream(streamed);
  }

  static Future<String> createTransaksi({
    int userId = 2,
    String? customerName,
    String? productName,
    int quantity = 0,
    int unitPrice = 0,
    int totalItem = 0,
    double subtotal = 0,
    double discount = 0,
    double total = 0,
    String paymentMethod = 'cash',
    String? notes,
    String status = 'sent',
    List<Map<String, dynamic>>? items,
  }) async {
    final response = await http.post(
      _uri('/transactions'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'customer_name': customerName,
        'product_name': productName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'total_item': totalItem,
        'subtotal': subtotal,
        'discount': discount,
        'total': total,
        'payment_method': paymentMethod,
        'notes': notes,
        'items': items,
        'status': status,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['transaction_number']?.toString() ??
          data['no_transaksi']?.toString() ??
          '';
    }

    throw Exception('Gagal membuat transaksi: ${response.body}');
  }

  static Future<Map<String, dynamic>> getTransaksi(String token) async {
    final list = await getTransaksiList();
    final transaksi = list.firstWhere(
      (item) =>
          (item['transaction_number']?.toString() ??
              item['no_transaksi']?.toString()) ==
          token,
      orElse: () => <String, dynamic>{},
    );

    if (transaksi.isEmpty) {
      throw Exception('Transaksi dengan token $token tidak ditemukan');
    }

    return {
      'token': transaksi['transaction_number'] ?? transaksi['no_transaksi'],
      'total': transaksi['total'],
      'status': transaksi['status'],
      'id': transaksi['id'],
      'raw': transaksi,
    };
  }

  static Future<void> appendTransaksiItems({
    required String token,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await http.put(
      _uri('/transactions/$token/append'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'items': items,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menambahkan item ke transaksi: ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getTransaksiList() async {
    final response = await http.get(_uri('/transactions'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil transaksi: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['transactions'] as List<dynamic>? ??
            data['transaksi'] as List<dynamic>? ??
            [])
        .cast<Map<String, dynamic>>();
  }

  static String getTransaksiExcelUrl({
    String? startDate,
    String? endDate,
    String? status,
  }) {
    final queryParams = <String, String>{};
    if (startDate != null && startDate.isNotEmpty) queryParams['startDate'] = startDate;
    if (endDate != null && endDate.isNotEmpty) queryParams['endDate'] = endDate;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    final uri = Uri.parse('$baseUrl/transactions/export-excel').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    return uri.toString();
  }

  static Future<List<int>> downloadTransaksiExcelBytes({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    final queryParams = <String, String>{};
    if (startDate != null && startDate.isNotEmpty) queryParams['startDate'] = startDate;
    if (endDate != null && endDate.isNotEmpty) queryParams['endDate'] = endDate;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;

    final uri = Uri.parse('$baseUrl/transactions/export-excel').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final response = await http.get(uri);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.bodyBytes;
    }
    throw Exception('Gagal mendownload berkas Excel (${response.statusCode}): ${response.body}');
  }

  static Future<void> updateTransaksiStatus(String id, String status) async {
    final response = await http.put(
      _uri('/transactions/$id/status'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal memperbarui status transaksi: ${response.body}');
    }
  }

  static Future<bool> bayar(
    String transactionId, {
    String paymentMethod = 'cash',
    String? paymentReference,
  }) async {
    try {
      final response = await http.put(
        _uri('/transactions/$transactionId/pay'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'payment_method': paymentMethod,
          'payment_reference': paymentReference,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }
    } catch (_) {
      // Fallback ke updateStatus jika rute /pay tidak merespons
    }

    await updateTransaksiStatus(transactionId, 'paid');
    return true;
  }

  static Future<Map<String, dynamic>> createPaymentCharge({
    required String token,
    required String paymentMethod,
    required double amount,
    String? customerName,
  }) async {
    final response = await http.post(
      _uri('/payment/charge'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': token,
        'payment_method': paymentMethod,
        'amount': amount,
        'customer_name': customerName,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['data'] as Map<String, dynamic>?) ?? data;
    }

    throw Exception('Gagal membuat tagihan pembayaran digital: ${response.body}');
  }

  static Future<Map<String, dynamic>> checkPaymentStatus(String token) async {
    final response = await http.get(_uri('/payment/status/$token'));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Gagal memeriksa status pembayaran: ${response.body}');
  }

  static Future<Map<String, dynamic>> simulatePaymentSuccess({
    required String token,
    String paymentMethod = 'qris',
    String? paymentReference,
  }) async {
    final response = await http.post(
      _uri('/payment/simulate-success'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': token,
        'payment_method': paymentMethod,
        'payment_reference': paymentReference,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Gagal mensimulasikan pembayaran: ${response.body}');
  }

  static Future<List<Map<String, dynamic>>> getProduk() async {
    final response = await http.get(_uri('/products'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil produk: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['products'] as List<dynamic>? ??
            data['produk'] as List<dynamic>? ??
            [])
        .cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getUsers() async {
    final response = await http.get(_uri('/auth/users'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil users: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['users'] as List<dynamic>? ??
            data['pengguna'] as List<dynamic>? ??
            [])
        .cast<Map<String, dynamic>>();
  }

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );
    final data = _safeParseJson(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Gagal login');
    }

    final user = (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return {
      'message': data['message']?.toString() ?? 'Berhasil login',
      'user': user,
    };
  }

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String role = 'kasir',
  }) async {
    final response = await http.post(
      _uri('/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    final data = _safeParseJson(response);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Gagal registrasi');
    }

    return {
      'message': data['message']?.toString() ?? 'Berhasil registrasi',
      'role': data['role']?.toString() ?? role,
    };
  }

  static Future<Map<String, dynamic>> requestPasswordReset({
    required String identifier,
  }) async {
    final response = await http.post(
      _uri('/auth/request-reset'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'identifier': identifier,
      }),
    );

    final data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Gagal meminta kode reset');
    }

    return data;
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    final response = await http.post(
      _uri('/auth/reset-password'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'code': code,
        'password': password,
      }),
    );

    final data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Gagal memperbarui sandi');
    }

    return data;
  }

  static Future<void> createProduk({
    required String code,
    required String name,
    required int price,
    String? description,
    String? category,
    int stock = 0,
    int minStock = 5,
    XFile? imageFile,
    int? userId,
  }) async {
    final Map<String, String> payloadFields = {
      'code': code,
      'name': name,
      'price': price.toString(),
      'description': description ?? '',
      'category': category ?? '',
      'stock': stock.toString(),
      'min_stock': minStock.toString(),
    };
    if (userId != null) {
      payloadFields['user_id'] = userId.toString();
    }

    final response = await _sendMultipart(
      'POST',
      '/products',
      fields: payloadFields,
      imageFile: imageFile,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal membuat produk: ${response.body}');
    }
  }

  static Future<void> updateProduk(
    String id, {
    String? code,
    String? name,
    int? price,
    String? description,
    String? category,
    int? stock,
    int? minStock,
    XFile? imageFile,
  }) async {
    final payload = <String, String>{};
    if (code != null) payload['code'] = code;
    if (name != null) payload['name'] = name;
    if (price != null) payload['price'] = price.toString();
    if (description != null) payload['description'] = description;
    if (category != null) payload['category'] = category;
    if (stock != null) payload['stock'] = stock.toString();
    if (minStock != null) payload['min_stock'] = minStock.toString();

    final response = await _sendMultipart(
      'PUT',
      '/products/$id',
      fields: payload,
      imageFile: imageFile,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal memperbarui produk: ${response.body}');
    }
  }

  static Future<void> quickRestock(String productId, int additionalStock) async {
    final response = await http.post(
      _uri('/products/$productId/restock'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'additional_stock': additionalStock}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menambah stok: ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getLowStockProducts({int? userId}) async {
    final path = userId != null ? '/products/low-stock?user_id=$userId' : '/products/low-stock';
    final response = await http.get(_uri(path));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil daftar stok menipis: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final list = data['products'] as List<dynamic>? ?? [];
    return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<void> deleteProduk(String id) async {
    final response = await http.delete(_uri('/products/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menghapus produk: ${response.body}');
    }
  }

  static Future<void> deleteTransaksi(String id) async {
    final response = await http.delete(_uri('/transactions/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menghapus transaksi: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getDashboardSummary() async {
    final response = await http.get(_uri('/statistik/summary'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil ringkasan dashboard: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> getProdukTerlaris() async {
    final response = await http.get(_uri('/statistik/produk-terlaris'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil produk terlaris: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return (data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getStatusStok() async {
    final response = await http.get(_uri('/statistik/status-stok'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil status stok: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return (data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getRevenueKategori() async {
    final response = await http.get(_uri('/statistik/revenue-kategori'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil revenue kategori: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return (data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getTransaksiPerJam() async {
    final response = await http.get(_uri('/statistik/transaksi-per-jam'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil transaksi per jam: ${response.body}');
    }

    final data = jsonDecode(response.body);
    return (data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  // ==========================================
  // DISBURSEMENT & AUTO-SETTLEMENT API METHODS
  // ==========================================

  static Future<ReconciliationSummary> getReconciliationSummary() async {
    final response = await http.get(_uri('/disbursement/reconciliation'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil data rekonsiliasi: ${response.body}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return ReconciliationSummary.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<List<StanSettlementItem>> getStanSettlementList() async {
    final response = await http.get(_uri('/disbursement/stans'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil daftar saldo stan: ${response.body}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['data'] as List<dynamic>? ?? [];
    return list.map((item) => StanSettlementItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  static Future<Map<String, dynamic>> getStanDisbursementDetail(int userId) async {
    final response = await http.get(_uri('/disbursement/stan/$userId'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil detail pencairan stan: ${response.body}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return body['data'] as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> processDisbursement({
    required dynamic stanId,
    String? paymentReference,
    String? transferMethod,
    String? notes,
    int? disbursedBy,
    bool isBatch = false,
  }) async {
    final payload = <String, dynamic>{
      'stan_id': stanId,
      'is_batch': isBatch,
      'payment_reference': paymentReference,
      'transfer_method': transferMethod ?? 'transfer_bank',
      'notes': notes,
      'disbursed_by': disbursedBy,
    };

    final response = await http.post(
      _uri('/disbursement/process'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(data?['error']?.toString() ?? 'Gagal memproses pencairan dana');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<List<DisbursementRecord>> getDisbursementHistory({int? stanId, String? status}) async {
    final queryParams = <String, String>{};
    if (stanId != null) queryParams['stan_id'] = stanId.toString();
    if (status != null) queryParams['status'] = status;

    final uri = _uri('/disbursement/history').replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await http.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil riwayat pencairan: ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['data'] as List<dynamic>? ?? [];
    return list.map((item) => DisbursementRecord.fromJson(item as Map<String, dynamic>)).toList();
  }

  static Future<DisbursementAccount?> getDisbursementAccount(int userId) async {
    final response = await http.get(_uri('/disbursement/account/$userId'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['data'] == null) return null;
    return DisbursementAccount.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> saveDisbursementAccount({
    required int userId,
    required String bankName,
    required String accountNumber,
    required String accountName,
    double commissionRate = 5.0,
  }) async {
    final payload = {
      'user_id': userId,
      'bank_name': bankName,
      'account_number': accountNumber,
      'account_name': accountName,
      'commission_rate': commissionRate,
    };

    final response = await http.post(
      _uri('/disbursement/account'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal menyimpan data rekening stan: ${response.body}');
    }
  }
}
