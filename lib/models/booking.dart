import 'ride.dart';

class BookingModel {
  final String id;
  final String rideId;
  final String passengerId;
  final int seatsBooked;
  final String? pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final double? partialDistanceKm;
  final double fareAmount;
  final String status;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final RideModel? ride;

  BookingModel({
    required this.id,
    required this.rideId,
    required this.passengerId,
    required this.seatsBooked,
    this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    this.partialDistanceKm,
    required this.fareAmount,
    required this.status,
    required this.createdAt,
    this.cancelledAt,
    this.ride,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return BookingModel(
      id: data['id'] ?? '',
      rideId: data['ride_id'] ?? '',
      passengerId: data['passenger_id'] ?? '',
      seatsBooked: data['seats_booked'] ?? 1,
      pickupAddress: data['pickup_address'],
      pickupLat: (data['pickup_lat'] as num?)?.toDouble() ?? 0.0,
      pickupLng: (data['pickup_lng'] as num?)?.toDouble() ?? 0.0,
      partialDistanceKm:
          (data['partial_distance_km'] as num?)?.toDouble(),
      fareAmount: (data['fare_amount'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] ?? 'confirmed',
      createdAt: DateTime.parse(
          data['created_at'] ?? DateTime.now().toIso8601String()),
      cancelledAt: data['cancelled_at'] != null
          ? DateTime.parse(data['cancelled_at'])
          : null,
      ride: data['ride'] != null
          ? RideModel.fromJson(data['ride'])
          : null,
    );
  }
}
