import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

enum StatusPillType { pending, confirmed, done, cancelled }

class StatusPill extends StatelessWidget {
  final StatusPillType type;
  final String? label;

  const StatusPill({super.key, required this.type, this.label});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();
    final displayLabel = label ?? config.$4;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: config.$1,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: config.$3, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(displayLabel, style: AppTextStyles.labelSmall.copyWith(color: config.$3)),
        ],
      ),
    );
  }

  (Color, Color, Color, String) _getConfig() {
    switch (type) {
      case StatusPillType.pending:
        return (AppColors.warningBg, AppColors.warning, AppColors.warning, 'Pending');
      case StatusPillType.confirmed:
        return (AppColors.primarySurface, AppColors.primary, AppColors.primary, 'Confirmed');
      case StatusPillType.done:
        return (AppColors.successBg, AppColors.success, AppColors.success, 'Done');
      case StatusPillType.cancelled:
        return (AppColors.errorBg, AppColors.error, AppColors.error, 'Cancelled');
    }
  }
}
