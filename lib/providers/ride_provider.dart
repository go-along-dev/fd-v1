import 'package:flutter/material.dart';
import '../models/ride.dart';
import '../models/ride_request.dart';
import '../core/api_client.dart';

class RideProvider extends ChangeNotifier {
  List<RideModel> _availableRides = [];
  List<RideModel> _postedRides = [];
  List<RideModel> _myRidesPassenger = [];
  List<RideRequest> _rideRequests = [];
  List<RideModel> _feedRides = [];
  
  bool _isLoading = false;
  String? _error;

  List<RideModel> get availableRides => _availableRides;
  List<RideModel> get postedRides => _postedRides;
  List<RideModel> get myRidesPassenger => _myRidesPassenger;
  List<RideRequest> get rideRequests => _rideRequests;
  List<RideModel> get feedRides => _feedRides;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> searchRides({
    required String origin,
    required String destination,
    required String date,
    int seats = 1,
  }) async {
    _setLoading(true);
    try {
      final response = await ApiClient.instance.get('/rides/search', params: {
        'origin': origin,
        'destination': destination,
        'date': date,
        'seats': seats,
      });
      final List list = response.data['data'] ?? [];
      _availableRides = list.map((e) => RideModel.fromJson(e)).toList();
      _feedRides = List.from(_availableRides);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPostedRides() async {
    _setLoading(true);
    try {
      final response = await ApiClient.instance.get('/rides/driver/my-rides');
      final List list = response.data['data'] ?? [];
      _postedRides = list.map((e) => RideModel.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMyRidesPassenger() async {
    _setLoading(true);
    try {
      final response = await ApiClient.instance.get('/bookings/my-bookings');
      final List list = response.data['data'] ?? [];
      _myRidesPassenger = list
          .where((e) => e['ride'] != null)
          .map((e) => RideModel.fromJson(e['ride']))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createRide(Map<String, dynamic> rideData) async {
    _setLoading(true);
    try {
      await ApiClient.instance.post('/rides', data: rideData);
      await loadPostedRides();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateRideStatus(String rideId, RideStatus newStatus) async {
    try {
      await ApiClient.instance.put('/rides/$rideId/status', data: {
        'status': newStatus.toString().split('.').last,
      });
      // Refresh local state
      await loadPostedRides();
      await loadMyRidesPassenger();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
