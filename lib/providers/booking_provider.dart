import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/booking.dart';

class BookingProvider extends ChangeNotifier {
  List<BookingModel> _myBookings = [];
  bool _loading = false;
  String? _error;

  List<BookingModel> get myBookings => _myBookings;
  bool get loading => _loading;
  String? get error => _error;

  Future<BookingModel?> createBooking({
    required String rideId,
    required int seatsBooked,
    required double pickupLat,
    required double pickupLng,
    String? pickupAddress,
  }) async {
    try {
      final response =
          await ApiClient.instance.post('/bookings', data: {
        'ride_id': rideId,
        'seats_booked': seatsBooked,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'pickup_address': pickupAddress,
      });
      await loadMyBookings();
      return BookingModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadMyBookings() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response =
          await ApiClient.instance.get('/bookings');
      final list =
          response.data['data'] as List? ?? [];
      _myBookings =
          list.map((b) => BookingModel.fromJson(b)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId,
      {String? reason}) async {
    await ApiClient.instance.delete('/bookings/$bookingId',
        data: {'cancellation_reason': reason ?? 'Cancelled by user'});
    await loadMyBookings();
  }
}
