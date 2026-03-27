class FareModel {
  final double distanceKm;
  final int durationMinutes;
  final double fuelCost;
  final double platformMargin;
  final double totalFare;
  final double perSeatFare;
  final bool minFareApplied;
  final FareBreakdown breakdown;

  FareModel({
    required this.distanceKm,
    required this.durationMinutes,
    required this.fuelCost,
    required this.platformMargin,
    required this.totalFare,
    required this.perSeatFare,
    required this.minFareApplied,
    required this.breakdown,
  });

  factory FareModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return FareModel(
      distanceKm: (data['distance_km'] as num).toDouble(),
      durationMinutes: data['duration_minutes'] ?? 0,
      fuelCost: (data['fuel_cost'] as num).toDouble(),
      platformMargin: (data['platform_margin'] as num).toDouble(),
      totalFare: (data['total_fare'] as num).toDouble(),
      perSeatFare: (data['per_seat_fare'] as num).toDouble(),
      minFareApplied: data['min_fare_applied'] ?? false,
      breakdown: FareBreakdown.fromJson(data['breakdown'] ?? {}),
    );
  }
}

class FareBreakdown {
  final double fuelPricePerLitre;
  final double mileageKmpl;
  final double fuelUsedLitres;
  final double marginPercent;

  FareBreakdown({
    required this.fuelPricePerLitre,
    required this.mileageKmpl,
    required this.fuelUsedLitres,
    required this.marginPercent,
  });

  factory FareBreakdown.fromJson(Map<String, dynamic> json) =>
      FareBreakdown(
        fuelPricePerLitre:
            (json['fuel_price_per_litre'] as num?)?.toDouble() ?? 103.0,
        mileageKmpl:
            (json['mileage_kmpl'] as num?)?.toDouble() ?? 15.0,
        fuelUsedLitres:
            (json['fuel_used_litres'] as num?)?.toDouble() ?? 0.0,
        marginPercent:
            (json['margin_percent'] as num?)?.toDouble() ?? 10.0,
      );
}
