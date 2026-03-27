import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class RouteInput extends StatelessWidget {
  final String fromText;
  final String toText;
  final VoidCallback? onFromTap;
  final VoidCallback? onToTap;

  const RouteInput({
    super.key,
    required this.fromText,
    required this.toText,
    this.onFromTap,
    this.onToTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row - From
          GestureDetector(
            onTap: onFromTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      fromText.isEmpty ? 'Starting from...' : fromText,
                      style: TextStyle(
                        fontSize: 14,
                        color: fromText.isEmpty
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.border,
            indent: 38,
          ),
          // Bottom row - To
          GestureDetector(
            onTap: onToTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      toText.isEmpty ? 'Where to?' : toText,
                      style: TextStyle(
                        fontSize: 14,
                        color: toText.isEmpty
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
