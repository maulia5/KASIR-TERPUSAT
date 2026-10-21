import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/kasir_models.dart';
import '../services/api_service.dart';

class ProdukProvider extends ChangeNotifier {
  final List<Product> products = [];
  bool loading = true;
  String? error;

  Future<void> loadProducts(int userId) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final rows = await ApiService.getProduk();
      final myProducts = rows
          .where((item) => item['user_id']?.toString() == userId.toString())
          .toList();

      final loaded = myProducts
          .map((item) {
            final imageRaw =
                item['image_url']?.toString() ?? item['gambar']?.toString();
            final imageUrl = (imageRaw == null || imageRaw.isEmpty)
                ? null
                : (imageRaw.startsWith('http')
                      ? imageRaw
                      : '${ApiService.publicBaseUrl}$imageRaw');

            final int minStock = (item['min_stock'] as num?)?.toInt() ??
                int.tryParse(item['min_stock']?.toString() ?? '') ??
                5;
            final int? uid = (item['user_id'] as num?)?.toInt() ?? int.tryParse(item['user_id']?.toString() ?? '');
            return Product(
              id: item['id'].toString(),
              name: item['name']?.toString() ?? item['nama']?.toString() ?? '-',
              price:
                  (item['price'] as num?)?.toInt() ??
                  int.tryParse(item['price']?.toString() ?? '') ??
                  (item['harga'] as num?)?.toInt() ??
                  int.tryParse(item['harga']?.toString() ?? '') ??
                  0,
              stock:
                  (item['stock'] as num?)?.toInt() ??
                  int.tryParse(item['stock']?.toString() ?? '') ??
                  (item['stok'] as num?)?.toInt() ??
                  int.tryParse(item['stok']?.toString() ?? '') ??
                  0,
              minStock: minStock,
              imageUrl: imageUrl,
              userId: uid,
              category: item['category']?.toString(),
              description: item['description']?.toString(),
            );
          })
          .toList(growable: false);

      products
        ..clear()
        ..addAll(loaded);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<Product> get lowStockProducts => products.where((p) => p.isLowStock).toList();

  Future<void> createProduct({
    required String name,
    required int price,
    required int stock,
    int minStock = 5,
    String? category,
    String? description,
    XFile? imageFile,
    required int userId,
  }) async {
    final code = 'PRD-${DateTime.now().millisecondsSinceEpoch}';
    await ApiService.createProduk(
      code: code,
      name: name,
      price: price,
      stock: stock,
      minStock: minStock,
      category: category,
      description: description,
      imageFile: imageFile,
      userId: userId,
    );
    await loadProducts(userId);
  }

  Future<void> updateProduct(Product p, {XFile? imageFile}) async {
    await ApiService.updateProduk(
      p.id,
      name: p.name,
      price: p.price,
      stock: p.stock,
      minStock: p.minStock,
      category: p.category,
      description: p.description,
      imageFile: imageFile,
    );
    if (p.userId != null) {
      await loadProducts(p.userId!);
    }
  }

  Future<void> quickRestock(String productId, int amount, int userId) async {
    await ApiService.quickRestock(productId, amount);
    await loadProducts(userId);
  }

  Future<void> deleteProduct(String id, int userId) async {
    await ApiService.deleteProduk(id);
    await loadProducts(userId);
  }

  String formatCurrency(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
    }
    return value < 0 ? '-Rp$buffer' : 'Rp$buffer';
  }
}
