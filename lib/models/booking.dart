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
  final bool isPaid;
  final DateTime createdAt;
  final DateTime? cancelledAt;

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
    required this.isPaid,
    required this.createdAt,
    this.cancelledAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final d = json['data'] ?? json;
    final dynamic paidRaw = d['is_paid'] ?? d['paid'] ?? d['isPaid'];
    final dynamic paymentStatusRaw =
        d['payment_status'] ?? d['paymentStatus'] ?? d['payment_state'];
    final bool paid = (paidRaw is bool && paidRaw == true) ||
        (paymentStatusRaw is String &&
            paymentStatusRaw.toLowerCase() == 'paid');
    return BookingModel(
      id: d['id'] ?? '',
      rideId: d['ride_id'] ?? '',
      passengerId: d['passenger_id'] ?? '',
      seatsBooked: d['seats_booked'] ?? 1,
      pickupAddress: d['pickup_address'],
      pickupLat: (d['pickup_lat'] as num?)?.toDouble() ?? 0.0,
      pickupLng: (d['pickup_lng'] as num?)?.toDouble() ?? 0.0,
      partialDistanceKm: (d['partial_distance_km'] as num?)?.toDouble(),
      fareAmount: (d['fare_amount'] as num?)?.toDouble() ?? 0.0,
      status: d['status'] ?? 'confirmed',
      isPaid: paid,
      createdAt: DateTime.parse(d['created_at'] ?? DateTime.now().toIso8601String()),
      cancelledAt: d['cancelled_at'] != null
          ? DateTime.parse(d['cancelled_at']) : null,
    );
  }

  bool get isConfirmed => status == 'confirmed';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}
