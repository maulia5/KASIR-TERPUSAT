import 'package:flutter/material.dart';

import '../services/api_service.dart';

class KasirScreenProvider extends ChangeNotifier {
  final TextEditingController tokenController = TextEditingController();

  Map<String, dynamic>? data;
  bool searching = false;
  bool paying = false;
  String? errorMessage;

  Future<void> cari() async {
    final token = tokenController.text.trim();
    if (token.isEmpty) {
      errorMessage = 'Token tidak boleh kosong.';
      data = null;
      notifyListeners();
      return;
    }

    searching = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await ApiService.getTransaksi(token);
      data = result;
    } catch (error) {
      data = null;
      errorMessage = error.toString();
    } finally {
      searching = false;
      notifyListeners();
    }
  }

  Future<void> bayar({String paymentMethod = 'cash'}) async {
    paying = true;
    errorMessage = null;
    notifyListeners();

    try {
      await ApiService.bayar(data!['id'].toString(), paymentMethod: paymentMethod);
      data?['status'] = 'paid';
      data?['payment_method'] = paymentMethod;
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      paying = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    tokenController.dispose();
    super.dispose();
  }
}
