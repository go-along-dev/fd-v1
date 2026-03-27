import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

class IconButtonWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;

  const IconButtonWidget({
    super.key,
    required this.child,
    required this.onPressed,
  });

  @override
  State<IconButtonWidget> createState() => _IconButtonWidgetState();
}

class _IconButtonWidgetState extends State<IconButtonWidget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: _pressed ? AppColors.primarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
          border: Border.all(
            color: _pressed ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
