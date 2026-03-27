class FareModel {
  final double distanceKm;
  final int durationMinutes;
  final double fuelCost;
  final double platformMargin;
  final double totalFare;
  final double perSeatFare;
  final bool minFareApplied;
  final double fuelPricePerLitre;
  final double mileageKmpl;

  FareModel({
    required this.distanceKm,
    required this.durationMinutes,
    required this.fuelCost,
    required this.platformMargin,
    required this.totalFare,
    required this.perSeatFare,
    required this.minFareApplied,
    required this.fuelPricePerLitre,
    required this.mileageKmpl,
  });

  factory FareModel.fromJson(Map<String, dynamic> json) {
    final d = json['data'] ?? json;
    final b = d['breakdown'] ?? {};
    return FareModel(
      distanceKm: (d['distance_km'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: d['duration_minutes'] ?? 0,
      fuelCost: (d['fuel_cost'] as num?)?.toDouble() ?? 0.0,
      platformMargin: (d['platform_margin'] as num?)?.toDouble() ?? 0.0,
      totalFare: (d['total_fare'] as num?)?.toDouble() ?? 0.0,
      perSeatFare: (d['per_seat_fare'] as num?)?.toDouble() ?? 0.0,
      minFareApplied: d['min_fare_applied'] ?? false,
      fuelPricePerLitre: (b['fuel_price_per_litre'] as num?)?.toDouble() ?? 103.0,
      mileageKmpl: (b['mileage_kmpl'] as num?)?.toDouble() ?? 15.0,
    );
  }

  String get formattedDistance => '${distanceKm.toStringAsFixed(1)} km';
  String get formattedDuration {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return h > 0 ? '${h}h ${m}min' : '${m}min';
  }
  String get formattedPerSeat => '₹${perSeatFare.toStringAsFixed(0)}';
  String get formattedTotal => '₹${totalFare.toStringAsFixed(0)}';
  String get formattedFuelCost => '₹${fuelCost.toStringAsFixed(0)}';
  String get formattedPlatformFee => '₹${platformMargin.toStringAsFixed(0)}';
}
