import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/api_client.dart';

class PaymentProvider extends ChangeNotifier {
  Razorpay? _razorpay;
  bool _loading = false;
  String? _paymentStatus;

  bool get loading => _loading;
  String? get paymentStatus => _paymentStatus;
  bool get isPaid => _paymentStatus == 'paid';

  void initialize({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    required Function(ExternalWalletResponse) onWallet,
  }) {
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, onError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, onWallet);
  }

  Future<void> initiatePayment({
    required String bookingId,
    required String userPhone,
    required String userName,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final r = await ApiClient.instance
          .post('/payments/create-order',
              data: {'booking_id': bookingId});
      final data = r.data['data'] ?? r.data;
      _razorpay!.open({
        'key': data['razorpay_key_id'],
        'amount': data['amount_paise'],
        'order_id': data['razorpay_order_id'],
        'name': 'GoAlong',
        'description': 'Ride Payment',
        'prefill': {'contact': userPhone, 'name': userName},
        'theme': {'color': '#2196F3'},
      });
    } catch (e) {
      _loading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    await ApiClient.instance.post('/payments/verify', data: {
      'razorpay_order_id': orderId,
      'razorpay_payment_id': paymentId,
      'razorpay_signature': signature,
    });
    _paymentStatus = 'paid';
    _loading = false;
    notifyListeners();
  }

  void clear() {
    _razorpay?.clear();
    _razorpay = null;
  }
}
