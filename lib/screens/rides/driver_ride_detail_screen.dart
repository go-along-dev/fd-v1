import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../models/ride.dart';
import '../../providers/ride_provider.dart';

class DriverRideDetailScreen extends StatefulWidget {
  final RideModel ride;

  const DriverRideDetailScreen({super.key, required this.ride});

  @override
  State<DriverRideDetailScreen> createState() =>
      _DriverRideDetailScreenState();
}

class _DriverRideDetailScreenState extends State<DriverRideDetailScreen>
    with TickerProviderStateMixin {
  bool _rideStarted = false;
  bool _isPaused = false;
  late AnimationController _slideController;
  late AnimationController _progressController;
  double _rideProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final seatsLeft = ride.totalSeats - ride.bookedSeats;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),

            // AppBar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  _buildBackButton(),
                  const SizedBox(width: 14),
                  Expanded(
                    child:
                        Text('Ride Details', style: AppTextStyles.h2),
                  ),
                  // ETA chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius:
                          BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 16, color: AppColors.primaryDark),
                        const SizedBox(width: 6),
                        Text(
                          'ETA 25 min',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Progress bar
            _buildAnimated(
              delay: 0.12,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ride Progress',
                            style: AppTextStyles.labelMedium),
                        AnimatedBuilder(
                          listenable: _progressController,
                          builder: (context, child) {
                            final val = (_rideProgress *
                                    _progressController.value *
                                    100)
                                .toInt();
                            return Text(
                              '$val%',
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: AppColors.primary),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppTheme.rFull),
                      child: AnimatedBuilder(
                        listenable: _progressController,
                        builder: (context, child) {
                          return LinearProgressIndicator(
                            value: _rideProgress *
                                _progressController.value,
                            backgroundColor: AppColors.surfaceVariant,
                            valueColor:
                                const AlwaysStoppedAnimation(
                                    AppColors.primary),
                            minHeight: 8,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     _buildAnimated(
                       delay: 0.18,
                       child: Container(
                         height: 200,
                         decoration: BoxDecoration(
                           color: AppColors.surfaceVariant,
                           borderRadius: BorderRadius.circular(AppTheme.rLg),
                           border: Border.all(color: AppColors.border),
                         ),
                         child: Center(
                           child: Column(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [
                               Icon(
                                 Icons.map_rounded,
                                 size: 48,
                                 color: AppColors.textTertiary
                                     .withValues(alpha: 0.5),
                               ),
                               const SizedBox(height: 8),
                               Text(
                                 'Live map view',
                                 style: AppTextStyles.bodySmall.copyWith(
                                     color: AppColors.textTertiary),
                               ),
                             ],
                           ),
                         ),
                       ),
                     ),

                     const SizedBox(height: 16),

                     // Route info card
                     _buildAnimated(
                       delay: 0.22,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.rLg),
                          boxShadow: AppTheme.shadowSm,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text('Route Details',
                                style: AppTextStyles.h3),
                            const SizedBox(height: 16),
                            // From
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('From',
                                          style:
                                              AppTextStyles.caption),
                                      const SizedBox(height: 2),
                                      Text(
                                        ride.from,
                                        style: AppTextStyles.body
                                            .copyWith(
                                          color:
                                              AppColors.textPrimary,
                                          fontWeight:
                                              FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // Dashed connector
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Column(
                                children: List.generate(
                                  3,
                                  (i) => Container(
                                    width: 2,
                                    height: 4,
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.3),
                                      borderRadius:
                                          BorderRadius.circular(1),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // To
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.error
                                          .withValues(alpha: 0.3),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('To',
                                          style:
                                              AppTextStyles.caption),
                                      const SizedBox(height: 2),
                                      Text(
                                        ride.to,
                                        style: AppTextStyles.body
                                            .copyWith(
                                          color:
                                              AppColors.textPrimary,
                                          fontWeight:
                                              FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Divider(
                                height: 1,
                                color: AppColors.borderLight),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                _miniStat(
                                    Icons.access_time_rounded,
                                    ride.time),
                                _miniStat(Icons.route_rounded,
                                    ride.distance),
                                _miniStat(
                                    Icons.event_seat_rounded,
                                    '$seatsLeft seat${seatsLeft == 1 ? '' : 's'} left'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Booked Passengers section
                    _buildAnimated(
                      delay: 0.30,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.rLg),
                          boxShadow: AppTheme.shadowSm,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Booked Passengers',
                                    style: AppTextStyles.h3),
                                const SizedBox(width: 8),
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppTheme.rFull),
                                  ),
                                  child: Text(
                                    '2',
                                    style: AppTextStyles.labelSmall
                                        .copyWith(
                                      color: AppColors.primaryDark,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildConfirmedPassengerCard(
                              name: 'Priya Sharma',
                              initial: 'P',
                              avatarColor: const Color(0xFF7C4DFF),
                              phone: '+91 98765 43210',
                              rating: '4.9',
                              paymentStatus: 'Paid',
                              paymentMethod: 'UPI',
                            ),
                            const SizedBox(height: 10),
                            _buildConfirmedPassengerCard(
                              name: 'Arjun Mehta',
                              initial: 'A',
                              avatarColor: const Color(0xFF0091EA),
                              phone: '+91 87654 32109',
                              rating: '4.7',
                              paymentStatus: 'Not Paid',
                              paymentMethod: 'Cash',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Pending Requests section
                    _buildAnimated(
                      delay: 0.38,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.rLg),
                          boxShadow: AppTheme.shadowSm,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Pending Requests',
                                    style: AppTextStyles.h3),
                                const SizedBox(width: 8),
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningBg,
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppTheme.rFull),
                                  ),
                                  child: Text(
                                    '2',
                                    style: AppTextStyles.labelSmall
                                        .copyWith(
                                      color: AppColors.warning,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildPendingPassengerCard(
                              name: 'Sneha Reddy',
                              initial: 'S',
                              avatarColor: const Color(0xFFE91E63),
                              timeAgo: '2 min ago',
                              paymentStatus: 'Not Paid',
                              paymentMethod: 'UPI',
                            ),
                            const SizedBox(height: 10),
                            _buildPendingPassengerCard(
                              name: 'Karan Patel',
                              initial: 'K',
                              avatarColor: const Color(0xFF00BCD4),
                              timeAgo: '5 min ago',
                              paymentStatus: 'Not Paid',
                              paymentMethod: 'Cash',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildAnimated(
                      delay: 0.46,
                      child: _rideStarted
                          ? Row(
                              children: [
                                Expanded(
                                  child: _actionButton(
                                    label: _isPaused ? 'Resume Ride' : 'Pause Ride',
                                    icon: _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                    isPrimary: false,
                                    onTap: () {
                                      setState(() => _isPaused = !_isPaused);
                                      HapticFeedback.mediumImpact();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _actionButton(
                                    label: 'Finish Ride',
                                    icon: Icons.flag_rounded,
                                    isPrimary: true,
                                    onTap: () {
                                      context.read<RideProvider>().updateRideStatus(
                                            widget.ride.id,
                                            RideStatus.completed,
                                          );
                                      setState(() {
                                        _rideStarted = false;
                                        _isPaused = false;
                                        _rideProgress = 1.0;
                                      });
                                      HapticFeedback.heavyImpact();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Ride to ${widget.ride.to} completed'),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ),
                              ],
                            )
                          : _actionButton(
                              label: 'Start Ride',
                              icon: Icons.play_arrow_rounded,
                              isPrimary: true,
                              onTap: () {
                                setState(() {
                                  _rideStarted = true;
                                  _isPaused = false;
                                  _rideProgress = 0.35;
                                });
                                _progressController.reset();
                                _progressController.forward();
                                HapticFeedback.heavyImpact();
                              },
                            ),
                    ),

                    if (!_rideStarted) ...[
                      const SizedBox(height: 12),
                      _buildAnimated(
                        delay: 0.52,
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppTheme.rLg),
                                  ),
                                  title: Text('Cancel Ride',
                                      style: AppTextStyles.h3),
                                  content: Text(
                                    'Are you sure you want to cancel this ride? All passengers will be notified.',
                                    style: AppTextStyles.body,
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx),
                                      child: Text(
                                        'No',
                                        style: AppTextStyles.button
                                            .copyWith(
                                                color: AppColors
                                                    .textSecondary),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        Navigator.of(context).pop();
                                      },
                                      child: Text(
                                        'Yes, Cancel',
                                        style: AppTextStyles.button
                                            .copyWith(
                                                color: AppColors
                                                    .error),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(
                                Icons.cancel_outlined,
                                size: 20),
                            label: Text(
                              'Cancel Ride',
                              style: AppTextStyles.buttonLarge
                                  .copyWith(color: AppColors.error),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(
                                  color: AppColors.error, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                        AppTheme.rFull),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmedPassengerCard({
    required String name,
    required String initial,
    required Color avatarColor,
    required String phone,
    required String rating,
    required String paymentStatus,
    required String paymentMethod,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: avatarColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppTheme.rSm),
            ),
            child: Center(
              child: Text(
                initial,
                style: AppTextStyles.labelLarge.copyWith(
                  color: avatarColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.labelLarge),
                const SizedBox(height: 3),
                 Row(
                   children: [
                     const Icon(Icons.star_rounded,
                         size: 12, color: AppColors.star),
                     const SizedBox(width: 3),
                     Text(
                       rating,
                       style: AppTextStyles.caption.copyWith(
                         fontWeight: FontWeight.w600,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Container(
                       width: 3,
                       height: 3,
                       decoration: BoxDecoration(
                         color: AppColors.textTertiary,
                         shape: BoxShape.circle,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Text(phone,
                         style: AppTextStyles.caption),
                   ],
                 ),
                const SizedBox(height: 3),
                Text(
                  'Payment: $paymentStatus',
                  style: AppTextStyles.caption.copyWith(
                    color: paymentStatus == 'Paid' ? AppColors.success : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Method: $paymentMethod',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => HapticFeedback.lightImpact(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius:
                    BorderRadius.circular(AppTheme.rSm),
              ),
              child: const Icon(
                Icons.phone_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingPassengerCard({
    required String name,
    required String initial,
    required Color avatarColor,
    required String timeAgo,
    required String paymentStatus,
    required String paymentMethod,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: avatarColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppTheme.rSm),
            ),
            child: Center(
              child: Text(
                initial,
                style: AppTextStyles.labelLarge.copyWith(
                  color: avatarColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.labelLarge),
                const SizedBox(height: 3),
                 Row(
                   children: [
                    Icon(Icons.access_time_rounded,
                        size: 11,
                        color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                     Text(timeAgo,
                         style: AppTextStyles.caption),
                   ],
                 ),
                const SizedBox(height: 3),
                Text(
                  'Payment: $paymentStatus',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Method: $paymentMethod',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Accept button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Accepted $name\'s request'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius:
                    BorderRadius.circular(AppTheme.rFull),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Text('Accept',
                  style: AppTextStyles.buttonSmall),
            ),
          ),
          const SizedBox(width: 8),
          // Decline button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Declined $name\'s request'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius:
                    BorderRadius.circular(AppTheme.rFull),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Decline',
                style: AppTextStyles.buttonSmall
                    .copyWith(color: AppColors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textTertiary),
        const SizedBox(width: 5),
        Text(
          text,
          style: AppTextStyles.bodySmall
              .copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildAnimated(
      {required double delay, required Widget child}) {
    return AnimatedBuilder(
      listenable: _slideController,
      builder: (context, ch) {
        final value = Curves.easeOutCubic.transform(
          ((_slideController.value - delay) / (1.0 - delay))
              .clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: ch),
        );
      },
      child: child,
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new,
          size: 17,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: isPrimary ? AppColors.primaryGradient : null,
          color: isPrimary ? null : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.rFull),
          border: isPrimary ? null : Border.all(color: AppColors.border),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isPrimary ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.buttonLarge.copyWith(
                color: isPrimary ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) => builder(context, child);
}
