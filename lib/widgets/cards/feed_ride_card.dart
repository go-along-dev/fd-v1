import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../tags/app_tag.dart';
import '../route_visual.dart';
import 'app_card.dart';

class FeedRideCard extends StatelessWidget {
  final String driverName;
  final String driverInitial;
  final Color driverAvatarColor;
  final double rating;
  final bool isVerified;
  final int rideCount;
  final String bookingType; // "FCFS" or "Request"
  final String from;
  final String to;
  final String departsAt;
  final String seatsLeft;
  final String distance;
  final String carInfo;
  final String pickupNote;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback? onTap;

  const FeedRideCard({
    super.key,
    required this.driverName,
    required this.driverInitial,
    required this.driverAvatarColor,
    required this.rating,
    required this.isVerified,
    required this.rideCount,
    required this.bookingType,
    required this.from,
    required this.to,
    required this.departsAt,
    required this.seatsLeft,
    required this.distance,
    required this.carInfo,
    required this.pickupNote,
    required this.actionLabel,
    required this.onAction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver row
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: driverAvatarColor,
                  child: Text(
                    driverInitial,
                    style: AppTextStyles.labelMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOnPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            driverName,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: AppColors.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 12, color: AppColors.star),
                          const SizedBox(width: 3),
                          Text(
                            rating.toStringAsFixed(1),
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$rideCount rides',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppTag(
                  label: bookingType,
                  type: bookingType == 'FCFS'
                      ? AppTagType.primary
                      : AppTagType.warning,
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Route visual bar
            RouteVisual(from: from, to: to),
            const SizedBox(height: 14),
            // 3-column stat grid
            Row(
              children: [
                _statColumn('Departs', departsAt),
                _statColumn('Seats Left', seatsLeft),
                _statColumn('Distance', distance),
              ],
            ),
            const SizedBox(height: 12),
            // Car info row
            Row(
              children: [
                Icon(Icons.directions_car_outlined,
                    size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 6),
                Text(carInfo, style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(height: 6),
            // Pickup row
            Row(
              children: [
                Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.textTertiary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    pickupNote,
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Action button
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: onAction,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Center(
                    child: Text(
                      actionLabel,
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
