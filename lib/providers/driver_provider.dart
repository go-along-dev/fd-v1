import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api_client.dart';

class DriverProvider extends ChangeNotifier {
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _status;
  final bool _loading = false;

  Map<String, dynamic>? get profile => _profile;
  Map<String, dynamic>? get status => _status;
  bool get loading => _loading;
  String get verificationStatus =>
      _status?['verification_status'] ?? 'pending';
  bool get isApproved => verificationStatus == 'approved';

  Future<void> registerDriver({
    required String vehicleNumber,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleType,
    String? vehicleColor,
    required String licenseNumber,
    required int seatCapacity,
    required double mileageKmpl,
  }) async {
    await ApiClient.instance.post('/drivers/register', data: {
      'vehicle_number': vehicleNumber,
      'vehicle_make': vehicleMake,
      'vehicle_model': vehicleModel,
      'vehicle_type': vehicleType,
      'vehicle_color': vehicleColor,
      'license_number': licenseNumber,
      'seat_capacity': seatCapacity,
      'mileage_kmpl': mileageKmpl,
    });
    await loadStatus();
  }

  Future<void> loadProfile() async {
    try {
      final r = await ApiClient.instance.get('/drivers/me');
      _profile = r.data['data'] ?? r.data;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadStatus() async {
    try {
      final r = await ApiClient.instance.get('/drivers/status');
      _status = r.data['data'] ?? r.data;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> uploadDocument({
    required String filePath,
    required String docType,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    await ApiClient.instance.postMultipart(
        '/drivers/documents?doc_type=$docType', formData);
    await loadProfile();
  }
}
