import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../tags/status_pill.dart';
import 'app_card.dart';

enum RideStatusType { pending, confirmed, done }

class RideCard extends StatelessWidget {
  final String from;
  final String to;
  final String statusText;
  final RideStatusType statusType;
  final String time;
  final String seats;
  final String distance;
  final VoidCallback? onTap;
  final Widget? actions;

  const RideCard({
    super.key,
    required this.from,
    required this.to,
    required this.statusText,
    required this.statusType,
    required this.time,
    required this.seats,
    required this.distance,
    this.onTap,
    this.actions,
  });

  StatusPillType get _pillType {
    switch (statusType) {
      case RideStatusType.pending:
        return StatusPillType.pending;
      case RideStatusType.confirmed:
        return StatusPillType.confirmed;
      case RideStatusType.done:
        return StatusPillType.done;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Route row
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          from,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          to,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Status pill
            StatusPill(label: statusText, type: _pillType),
            const SizedBox(height: 12),
            // Meta row
            Row(
              children: [
                _metaItem(Icons.access_time, time),
                const SizedBox(width: 16),
                _metaItem(Icons.person_outline, seats),
                const SizedBox(width: 16),
                _metaItem(Icons.straighten, distance),
              ],
            ),
            if (actions != null) ...[
              const SizedBox(height: 12),
              Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 12),
              actions!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _metaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
