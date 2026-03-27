import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../tags/status_pill.dart';
import '../avatar.dart';

/// Booking status types for visual styling
enum BookingStatusType { pending, confirmed, inProgress, completed, cancelled }

/// A premium booking card widget displaying ride booking information
/// with route, driver info, status, and contextual action buttons.
class BookingCard extends StatefulWidget {
  /// Origin location name
  final String from;

  /// Destination location name
  final String to;

  /// Display text for status pill
  final String statusText;

  /// Status type for styling
  final BookingStatusType statusType;

  /// Driver's name
  final String driverName;

  /// Driver's initials for avatar
  final String driverInitial;

  /// Driver's rating (optional)
  final double? driverRating;

  /// Booking date string
  final String date;

  /// Departure time string
  final String time;

  /// Price display string
  final String price;

  /// Callback when card is tapped
  final VoidCallback? onTap;

  /// Primary action button label (optional)
  final String? primaryActionLabel;

  /// Primary action callback
  final VoidCallback? onPrimaryAction;

  /// Secondary action button label (optional)
  final String? secondaryActionLabel;

  /// Secondary action callback
  final VoidCallback? onSecondaryAction;

  const BookingCard({
    super.key,
    required this.from,
    required this.to,
    required this.statusText,
    required this.statusType,
    required this.driverName,
    required this.driverInitial,
    this.driverRating,
    required this.date,
    required this.time,
    required this.price,
    this.onTap,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  StatusPillType get _pillType {
    switch (widget.statusType) {
      case BookingStatusType.pending:
        return StatusPillType.pending;
      case BookingStatusType.confirmed:
      case BookingStatusType.inProgress:
        return StatusPillType.confirmed;
      case BookingStatusType.completed:
        return StatusPillType.done;
      case BookingStatusType.cancelled:
        return StatusPillType.cancelled;
    }
  }

  bool get _hasActions =>
      widget.primaryActionLabel != null || widget.secondaryActionLabel != null;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animController.reverse();
    widget.onTap?.call();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? _handleTapDown : null,
      onTapUp: widget.onTap != null ? _handleTapUp : null,
      onTapCancel: widget.onTap != null ? _handleTapCancel : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rXl),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: _isPressed ? AppTheme.shadowSm : AppTheme.shadowMd,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.rXl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main content padding
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Route row
                      _buildRouteRow(),
                      const SizedBox(height: 12),

                      // Status pill
                      StatusPill(label: widget.statusText, type: _pillType),
                      const SizedBox(height: 16),

                      // Driver info row
                      _buildDriverRow(),
                      const SizedBox(height: 14),

                      // Date/time/price row
                      _buildInfoRow(),
                    ],
                  ),
                ),

                // Action buttons
                if (_hasActions) ...[
                  Divider(height: 1, color: AppColors.border),
                  _buildActionsRow(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteRow() {
    return Row(
      children: [
        // Route icon
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppTheme.rSm),
          ),
          child: const Icon(
            Icons.route_rounded,
            size: 16,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        // Route text
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  widget.from,
                  style: AppTextStyles.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              Flexible(
                child: Text(
                  widget.to,
                  style: AppTextStyles.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDriverRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
      ),
      child: Row(
        children: [
          // Driver avatar
          AppAvatar(
            initial: widget.driverInitial,
            size: 40,
            backgroundColor: AppColors.primary,
          ),
          const SizedBox(width: 12),
          // Driver info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.driverName,
                  style: AppTextStyles.labelLarge,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      size: 12,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Driver',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Rating
          if (widget.driverRating != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.rFull),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: AppColors.star,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.driverRating!.toStringAsFixed(1),
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow() {
    return Row(
      children: [
        // Date
        _buildInfoItem(Icons.calendar_today_rounded, widget.date),
        const SizedBox(width: 16),
        // Time
        _buildInfoItem(Icons.access_time_rounded, widget.time),
        const Spacer(),
        // Price
        Text(
          widget.price,
          style: AppTextStyles.price,
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 6),
        Text(text, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _buildActionsRow() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Secondary action
          if (widget.secondaryActionLabel != null)
            Expanded(
              child: _ActionButton(
                label: widget.secondaryActionLabel!,
                onPressed: widget.onSecondaryAction,
                isPrimary: false,
              ),
            ),
          if (widget.secondaryActionLabel != null &&
              widget.primaryActionLabel != null)
            const SizedBox(width: 12),
          // Primary action
          if (widget.primaryActionLabel != null)
            Expanded(
              child: _ActionButton(
                label: widget.primaryActionLabel!,
                onPressed: widget.onPrimaryAction,
                isPrimary: true,
              ),
            ),
        ],
      ),
    );
  }
}

/// Internal action button widget with press animation
class _ActionButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    this.onPressed,
    required this.isPrimary,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: widget.isPrimary ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            border: widget.isPrimary
                ? null
                : Border.all(color: AppColors.border, width: 1.5),
            boxShadow: widget.isPrimary && !_isPressed
                ? [
                    BoxShadow(
                      color: AppColors.shadowGreen,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              widget.label,
              style: AppTextStyles.button.copyWith(
                color:
                    widget.isPrimary ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
