import 'package:flutter/material.dart';
import '../models/wallet.dart';
import '../core/api_client.dart';

class WalletProvider extends ChangeNotifier {
  double _balance = 0;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  double get balance => _balance;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalReceived => _transactions
      .where((t) => t.isCredit)
      .fold(0, (sum, t) => sum + t.rawAmount);

  double get withdrawn => _transactions
      .where((t) => !t.isCredit)
      .fold(0, (sum, t) => sum + t.rawAmount);

  Future<void> loadWallet() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.instance.get('/wallet');
      final data = response.data['data'] ?? response.data;
      _balance = (data['balance'] as num?)?.toDouble() ?? 0.0;
      await loadTransactions();
    } catch (e) {
      debugPrint('Error loading wallet: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions() async {
    try {
      final response = await ApiClient.instance.get('/wallet/transactions');
      final List list = response.data['data'] ?? [];
      _transactions = list.map((e) => TransactionModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  Future<void> withdraw(double amount, String upiId) async {
    try {
      await ApiClient.instance.post('/wallet/withdraw', data: {
        'amount': amount,
        'upi_id': upiId,
      });
      await loadWallet();
    } catch (e) {
      rethrow;
    }
  }
}
