import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// A reusable loading overlay widget with animated entrance/exit,
/// semi-transparent background, and optional loading message.
class LoadingOverlay extends StatefulWidget {
  /// Whether the overlay is visible
  final bool isLoading;

  /// Optional loading message to display below spinner
  final String? message;

  /// Background color (defaults to semi-transparent black)
  final Color? backgroundColor;

  /// Spinner color (defaults to primary green)
  final Color? spinnerColor;

  /// Child widget to display beneath the overlay
  final Widget child;

  /// Animation duration for fade in/out
  final Duration animationDuration;

  /// Whether to block interaction with child when loading
  final bool blockInteraction;

  /// Whether to show a card behind the spinner
  final bool showCard;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.backgroundColor,
    this.spinnerColor,
    this.animationDuration = const Duration(milliseconds: 300),
    this.blockInteraction = true,
    this.showCard = true,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      ),
    );

    if (widget.isLoading) {
      _animController.forward();
    }
  }

  @override
  void didUpdateWidget(LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Child widget
        widget.child,

        // Overlay
        AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            if (_animController.isDismissed) {
              return const SizedBox.shrink();
            }
            return FadeTransition(
              opacity: _fadeAnimation,
              child: child,
            );
          },
          child: _buildOverlay(),
        ),
      ],
    );
  }

  Widget _buildOverlay() {
    return GestureDetector(
      onTap: widget.blockInteraction ? () {} : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: widget.backgroundColor ?? AppColors.overlay,
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: widget.showCard
                ? _buildLoadingCard()
                : _buildSimpleSpinner(),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.message != null ? 32 : 24,
        vertical: 24,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSpinner(),
          if (widget.message != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.message!,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSimpleSpinner() {
    return _buildSpinner();
  }

  Widget _buildSpinner() {
    return SizedBox(
      width: 48,
      height: 48,
      child: _AnimatedSpinner(
        color: widget.spinnerColor ?? AppColors.primary,
        size: 48,
        strokeWidth: 3,
      ),
    );
  }
}

/// A custom animated spinner with primary green color
class _AnimatedSpinner extends StatefulWidget {
  final Color color;
  final double size;
  final double strokeWidth;

  const _AnimatedSpinner({
    required this.color,
    this.size = 48,
    this.strokeWidth = 3,
  });

  @override
  State<_AnimatedSpinner> createState() => _AnimatedSpinnerState();
}

class _AnimatedSpinnerState extends State<_AnimatedSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _SpinnerPainter(
            color: widget.color,
            progress: _controller.value,
            strokeWidth: widget.strokeWidth,
          ),
        );
      },
    );
  }
}

/// Custom painter for animated spinner
class _SpinnerPainter extends CustomPainter {
  final Color color;
  final double progress;
  final double strokeWidth;

  _SpinnerPainter({
    required this.color,
    required this.progress,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle (faded)
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Animated arc
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Create smooth arc animation
    const startOffset = -90.0 * (3.14159 / 180);
    final sweepAngle = 2 * 3.14159 * (0.25 + 0.5 * _easeInOut(progress));
    final rotationAngle = 2 * 3.14159 * progress;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationAngle);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startOffset,
      sweepAngle,
      false,
      arcPaint,
    );

    canvas.restore();
  }

  double _easeInOut(double t) {
    return t < 0.5 ? 2 * t * t : 1 - (-2 * t + 2) * (-2 * t + 2) / 2;
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Extension to show loading overlay as a modal dialog
extension LoadingOverlayExtension on BuildContext {
  /// Shows a loading overlay dialog
  Future<void> showLoadingOverlay({
    String? message,
    bool barrierDismissible = false,
  }) {
    return showDialog(
      context: this,
      barrierDismissible: barrierDismissible,
      barrierColor: AppColors.overlay,
      builder: (context) => _LoadingDialog(message: message),
    );
  }

  /// Hides the loading overlay dialog
  void hideLoadingOverlay() {
    Navigator.of(this).pop();
  }
}

/// Loading dialog widget
class _LoadingDialog extends StatefulWidget {
  final String? message;

  const _LoadingDialog({this.message});

  @override
  State<_LoadingDialog> createState() => _LoadingDialogState();
}

class _LoadingDialogState extends State<_LoadingDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: widget.message != null ? 32 : 24,
            vertical: 24,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rXl),
            boxShadow: AppTheme.shadowLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: _AnimatedSpinner(color: AppColors.primary, size: 48, strokeWidth: 3),
              ),
              if (widget.message != null) ...[
                const SizedBox(height: 16),
                Text(
                  widget.message!,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Static utility for programmatic loading overlay control
class LoadingOverlayController {
  static OverlayEntry? _overlayEntry;

  /// Show loading overlay programmatically
  static void show(
    BuildContext context, {
    String? message,
  }) {
    if (_overlayEntry != null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => _FullScreenLoadingOverlay(message: message),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  /// Hide the loading overlay
  static void hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }
}

/// Full screen loading overlay for programmatic use
class _FullScreenLoadingOverlay extends StatefulWidget {
  final String? message;

  const _FullScreenLoadingOverlay({this.message});

  @override
  State<_FullScreenLoadingOverlay> createState() =>
      _FullScreenLoadingOverlayState();
}

class _FullScreenLoadingOverlayState extends State<_FullScreenLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          color: AppColors.overlay,
          child: Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.message != null ? 32 : 24,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.rXl),
                  boxShadow: AppTheme.shadowLg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: _AnimatedSpinner(color: AppColors.primary, size: 48, strokeWidth: 3),
                    ),
                    if (widget.message != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        widget.message!,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
