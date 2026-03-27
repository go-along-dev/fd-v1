import 'package:flutter/material.dart';

enum BookingMode { fcfs, request }

enum RideStatus { active, pending, confirmed, completed, inProgress, cancelled }

enum PaymentMethod { wallet, upiCard, cash }

class RideModel {
  final String id;
  final String driverName;
  final String driverInitial;
  final Color? driverAvatarColor;
  final double driverRating;
  final String carModel;
  final String carPlate;
  final String carColor;
  final String carType;
  final String from;
  final String to;
  final String time;
  final String pickupPoint;
  final String phone;
  final int totalSeats;
  final int bookedSeats;
  final String distance;
  final BookingMode bookingMode;
  RideStatus status;
  final PaymentMethod paymentMethod;
  final double? tollAmount;
  final double? earnings;
  final int? rideCount;

  RideModel({
    required this.id,
    required this.driverName,
    required this.driverInitial,
    this.driverAvatarColor,
    required this.driverRating,
    required this.carModel,
    required this.carPlate,
    required this.carColor,
    required this.carType,
    required this.from,
    required this.to,
    required this.time,
    required this.pickupPoint,
    required this.phone,
    required this.totalSeats,
    required this.bookedSeats,
    required this.distance,
    required this.bookingMode,
    required this.status,
    required this.paymentMethod,
    this.tollAmount,
    this.earnings,
    this.rideCount,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return RideModel(
      id: data['id'] ?? '',
      driverName: data['driver_name'] ?? 'Unknown',
      driverInitial: (data['driver_name'] ?? 'U').substring(0, 1),
      driverAvatarColor: null, // Can be computed based on name if needed
      driverRating: (data['driver_rating'] as num?)?.toDouble() ?? 4.0,
      carModel: data['car_model'] ?? '',
      carPlate: data['car_plate'] ?? '',
      carColor: data['car_color'] ?? '',
      carType: data['car_type'] ?? 'Sedan',
      from: data['origin'] ?? data['from'] ?? '',
      to: data['destination'] ?? data['to'] ?? '',
      time: data['departure_time'] ?? data['time'] ?? '0:00 AM',
      pickupPoint: data['pickup_point'] ?? '',
      phone: data['driver_phone'] ?? data['phone'] ?? '',
      totalSeats: data['total_seats'] ?? 4,
      bookedSeats: data['booked_seats'] ?? 0,
      distance: data['distance_km']?.toString() ?? data['distance'] ?? '0 km',
      bookingMode: data['booking_mode'] == 'request'
          ? BookingMode.request
          : BookingMode.fcfs,
      status: _parseRideStatus(data['status']),
      paymentMethod: _parsePaymentMethod(data['payment_method']),
      tollAmount: (data['toll_amount'] as num?)?.toDouble(),
      earnings: (data['estimated_earnings'] as num?)?.toDouble(),
      rideCount: data['driver_ride_count'] as int?,
    );
  }

  static RideStatus _parseRideStatus(dynamic status) {
    switch (status?.toString().toLowerCase()) {
      case 'active':
        return RideStatus.active;
      case 'pending':
        return RideStatus.pending;
      case 'confirmed':
        return RideStatus.confirmed;
      case 'completed':
        return RideStatus.completed;
      case 'in_progress':
        return RideStatus.inProgress;
      case 'cancelled':
        return RideStatus.cancelled;
      default:
        return RideStatus.active;
    }
  }

  static PaymentMethod _parsePaymentMethod(dynamic method) {
    switch (method?.toString().toLowerCase()) {
      case 'wallet':
        return PaymentMethod.wallet;
      case 'upi_card':
      case 'card':
        return PaymentMethod.upiCard;
      default:
        return PaymentMethod.cash;
    }
  }
}
