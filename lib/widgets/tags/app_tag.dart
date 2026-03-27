import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

enum AppTagType { primary, warning, success, grey }

class AppTag extends StatelessWidget {
  final String label;
  final AppTagType type;

  const AppTag({super.key, required this.label, this.type = AppTagType.primary});

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: colors.$2, width: 1),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(color: colors.$3),
      ),
    );
  }

  (Color, Color, Color) _getColors() {
    switch (type) {
      case AppTagType.primary:
        return (AppColors.primarySurface, AppColors.primaryMuted, AppColors.primaryDark);
      case AppTagType.warning:
        return (AppColors.warningBg, AppColors.warning, AppColors.warning);
      case AppTagType.success:
        return (AppColors.successBg, AppColors.success, AppColors.success);
      case AppTagType.grey:
        return (AppColors.surfaceVariant, AppColors.border, AppColors.textSecondary);
    }
  }
}
