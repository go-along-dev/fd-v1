import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/ride.dart';
import '../models/fare_model.dart';

class RideProvider extends ChangeNotifier {
  List<RideModel> _searchResults = [];
  List<RideModel> _myRides = [];
  FareModel? _fareEstimate;
  bool _loading = false;
  bool _fareLoading = false;
  String? _error;

  List<RideModel> get searchResults => _searchResults;
  List<RideModel> get myRides => _myRides;
  FareModel? get fareEstimate => _fareEstimate;
  bool get loading => _loading;
  bool get fareLoading => _fareLoading;
  String? get error => _error;

  String _formatApiDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> searchRides({
    required double srcLat,
    required double srcLng,
    required double dstLat,
    required double dstLng,
    required String date,
    int seats = 1,
    double radiusKm = 15.0,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final r = await ApiService.instance.get('/rides', params: {
        'source_lat': srcLat,
        'source_lng': srcLng,
        'dest_lat': dstLat,
        'dest_lng': dstLng,
        'date': date,
        'seats': seats,
        'radius_km': radiusKm,
      });
      final List list = r.data['data'] ?? r.data;
      _searchResults = list.map((r) => RideModel.fromJson(r)).toList();
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<RideModel?> getRideById(String id) async {
    try {
      final r = await ApiService.instance.get('/rides/$id');
      return RideModel.fromJson(r.data);
    } catch (_) { return null; }
  }

  Future<void> loadMyRides() async {
    _loading = true;
    notifyListeners();
    try {
      final r = await ApiService.instance.get('/rides/my-rides');
      final list = r.data['data'] as List? ?? r.data as List? ?? [];
      _myRides = list.map((r) => RideModel.fromJson(r)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<RideModel?> createRide({
    required String sourceAddress,
    required double sourceLat,
    required double sourceLng,
    String? sourceCity,
    required String destAddress,
    required double destLat,
    required double destLng,
    String? destCity,
    required DateTime departureTime,
    required int totalSeats,
  }) async {
    final r = await ApiService.instance.post('/rides', data: {
      'source_address': sourceAddress,
      'source_lat': sourceLat,
      'source_lng': sourceLng,
      'source_city': sourceCity,
      'dest_address': destAddress,
      'dest_lat': destLat,
      'dest_lng': destLng,
      'dest_city': destCity,
      'departure_date': _formatApiDate(departureTime),
      'departure_time': departureTime.toIso8601String(),
      'total_seats': totalSeats,
    });
    await loadMyRides();
    return RideModel.fromJson(r.data);
  }

  Future<void> departRide(String id) async {
    await ApiService.instance.post('/rides/$id/depart');
    await loadMyRides();
  }

  Future<void> completeRide(String id) async {
    await ApiService.instance.post('/rides/$id/complete');
    await loadMyRides();
  }

  Future<void> cancelRide(String id) async {
    await ApiService.instance.delete('/rides/$id');
    await loadMyRides();
  }

  Future<List<Map<String, dynamic>>> geocodeAddress(String query) async {
    try {
      final r = await ApiService.instance.get('/rides/geocode', params: {'q': query});
      return List<Map<String, dynamic>>.from(r.data['data'] as List? ?? r.data as List? ?? []);
    } catch (_) { return []; }
  }

  Future<void> fetchFareEstimate({
    required double srcLat,
    required double srcLng,
    required double dstLat,
    required double dstLng,
    required int seats,
    double mileageKmpl = 15.0,
  }) async {
    _fareLoading = true;
    _fareEstimate = null;
    notifyListeners();
    try {
      _fareEstimate = await ApiService.instance.calculateFare(
        srcLat: srcLat,
        srcLng: srcLng,
        dstLat: dstLat,
        dstLng: dstLng,
        seats: seats,
        mileageKmpl: mileageKmpl,
      );
    } catch (e) {
      debugPrint('Fare calculation error: $e');
      _fareEstimate = null;
    } finally {
      _fareLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getRideBookings(String rideId) async {
    try {
      final r = await ApiService.instance.get('/rides/$rideId/bookings');
      return List<Map<String, dynamic>>.from(r.data['data'] as List? ?? r.data as List? ?? []);
    } catch (_) { return []; }
  }

  void clearFareEstimate() {
    _fareEstimate = null;
    notifyListeners();
  }

  Future<void> updateRideStatus(String id, RideStatus status) async {
    if (status == RideStatus.completed) {
      await completeRide(id);
    } else if (status == RideStatus.inProgress) {
      await departRide(id);
    } else if (status == RideStatus.cancelled) {
      await cancelRide(id);
    }
  }
}
