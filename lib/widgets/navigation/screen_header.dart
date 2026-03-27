import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'back_button.dart' as nav;

class ScreenHeader extends StatelessWidget {
  final String? title;
  final VoidCallback onBack;
  final Widget? trailing;
  final Widget? leading;

  const ScreenHeader({
    super.key,
    this.title,
    required this.onBack,
    this.trailing,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 14),
      child: Row(
        children: [
          leading ??
              nav.BackButton(onPressed: onBack),
          if (title != null)
            Expanded(
              child: Center(
                child: Text(
                  title!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          if (trailing != null)
            trailing!
          else
            const SizedBox(width: 38),
        ],
      ),
    );
  }
}
