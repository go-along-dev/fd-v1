import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api_client.dart';

class WalletProvider extends ChangeNotifier {
  Map<String, dynamic>? _wallet;
  List<Map<String, dynamic>> _transactions = [];
  bool _loading = false;

  Map<String, dynamic>? get wallet => _wallet;
  List<Map<String, dynamic>> get transactions => _transactions;
  bool get loading => _loading;
  double get balance => (_wallet?['balance'] as num?)?.toDouble() ?? 0.0;

  Future<void> loadWallet() async {
    _loading = true;
    notifyListeners();
    try {
      final r = await ApiClient.instance.get('/wallet');
      _wallet = r.data['data'] ?? r.data;
    } catch (_) {}
    finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions({int page = 1}) async {
    try {
      final r = await ApiClient.instance.get('/wallet/transactions',
          params: {'page': page, 'per_page': 20});
      _transactions = List<Map<String, dynamic>>.from(
          r.data['data'] as List? ?? []);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> requestWithdrawal({
    required double amount,
    required String upiId,
  }) async {
    await ApiClient.instance.post('/wallet/withdraw',
        data: {'amount': amount, 'upi_id': upiId});
    await loadWallet();
    await loadTransactions();
  }

  Future<void> requestCashback({
    required String rideId,
    required double amount,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'ride_id': rideId,
      'amount': amount.toString(),
      'toll_proof': await MultipartFile.fromFile(filePath),
    });
    await ApiClient.instance.postMultipart('/wallet/cashback', formData);
    await loadWallet();
    await loadTransactions();
  }
}
