import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color ?? AppColors.primary,
        ),
      ),
    );
  }
}
