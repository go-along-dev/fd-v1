import 'package:flutter/material.dart';
import '../models/fare_model.dart';

class FareCard extends StatelessWidget {
  final FareModel fare;
  final int seats;

  const FareCard({super.key, required this.fare, required this.seats});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              Icon(Icons.calculate_outlined, color: Theme.of(context).primaryColor),
              SizedBox(width: 8),
              Text('Fare Breakdown',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ]),
            Divider(height: 20),

            // Route info
            _row('📍 Distance', '${fare.distanceKm.toStringAsFixed(1)} km'),
            _row('⏱ Duration',
                '${(fare.durationMinutes ~/ 60)}h ${fare.durationMinutes % 60}min'),
            SizedBox(height: 8),

            // Fare breakdown
            _row('⛽ Fuel Cost',
                '₹${fare.fuelCost.toStringAsFixed(0)}',
                subtitle:
                    '${(fare.distanceKm / fare.mileageKmpl).toStringAsFixed(1)}L × ₹${fare.fuelPricePerLitre}/L'),
            _row('🏢 Platform Fee',
                '₹${fare.platformMargin.toStringAsFixed(0)}',
                subtitle: '${(fare.fuelCost > 0 ? (fare.platformMargin / fare.fuelCost * 100).toStringAsFixed(0) : '0')}% of fuel'),
            Divider(height: 16),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Fare',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text('₹${fare.totalFare.toStringAsFixed(0)}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Theme.of(context).primaryColor)),
              ],
            ),
            SizedBox(height: 8),

            // Per seat
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Per Seat (÷$seats)',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('₹${fare.perSeatFare.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Theme.of(context).primaryColor)),
                ],
              ),
            ),

            if (fare.minFareApplied) ...[
              SizedBox(height: 8),
              Text(
                '* Minimum fare applied',
                style: TextStyle(
                    fontSize: 12, color: Colors.orange),
              ),
            ],

            // Cash payment note
            SizedBox(height: 12),
            Row(children: [
              Icon(Icons.info_outline, size: 14, color: Colors.grey),
              SizedBox(width: 4),
              Text('Pay cash directly to driver after ride',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {String? subtitle}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label),
              if (subtitle != null)
                Text(subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
            ]),
            Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      );
}
