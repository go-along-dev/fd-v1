import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StepDots extends StatelessWidget {
  final int total;
  final int current;

  const StepDots({
    super.key,
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isActive = index == current;
        final isDone = index < current;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isActive ? 22 : 7,
          height: isActive ? 7 : 7,
          margin: EdgeInsets.only(right: index < total - 1 ? 6 : 0),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : isDone
                    ? AppColors.primaryLight
                    : AppColors.borderDark,
            borderRadius: BorderRadius.circular(isActive ? 4 : 9999),
          ),
        );
      }),
    );
  }
}
