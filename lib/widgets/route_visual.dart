import 'package:flutter/material.dart';
import '../theme/app_colors.dart';


class RouteVisual extends StatelessWidget {
  final String from;
  final String to;

  const RouteVisual({
    super.key,
    required this.from,
    required this.to,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(9),
        gradient: LinearGradient(
          colors: [
            AppColors.primarySurface,
            AppColors.background,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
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
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '--- \u203a',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
                letterSpacing: -1,
              ),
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
    );
  }
}
