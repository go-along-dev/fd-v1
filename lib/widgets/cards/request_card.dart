import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../tags/status_pill.dart';
import '../buttons/primary_button.dart';
import '../buttons/outline_button.dart' as ob;
import 'app_card.dart';

class RequestCard extends StatelessWidget {
  final String name;
  final String initial;
  final Color avatarColor;
  final String timeAgo;
  final String from;
  final String to;
  final String price;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const RequestCard({
    super.key,
    required this.name,
    required this.initial,
    required this.avatarColor,
    required this.timeAgo,
    required this.from,
    required this.to,
    required this.price,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver row
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: avatarColor,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      timeAgo,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const StatusPill(
                label: 'Pending',
                type: StatusPillType.pending,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Route with price
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        from,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        to,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: AppTextStyles.price,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Accept / Decline buttons
          Row(
            children: [
              Expanded(
                child: ob.OutlineButton(
                  label: 'Decline',
                  onPressed: onDecline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'Accept',
                  onPressed: onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
