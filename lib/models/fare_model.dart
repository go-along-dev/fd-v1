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
    // Helper to safely parse both String and num into double
    double parse(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    final d = json['data'] ?? json;
    final b = d['breakdown'] ?? {};
    
    return FareModel(
      distanceKm: parse(d['distance_km']),
      durationMinutes: d['duration_minutes'] ?? 0,
      fuelCost: parse(d['fuel_cost']),
      platformMargin: parse(d['platform_margin']),
      totalFare: parse(d['total_fare']),
      perSeatFare: parse(d['per_seat_fare']),
      minFareApplied: d['min_fare_applied'] ?? false,
      fuelPricePerLitre: parse(b['fuel_price_per_litre'] == null ? 103.0 : b['fuel_price_per_litre']),
      mileageKmpl: parse(b['mileage_kmpl'] == null ? 15.0 : b['mileage_kmpl']),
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
