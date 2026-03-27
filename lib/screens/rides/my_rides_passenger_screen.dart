import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import '../chat/chat_screen.dart';
import '../share/share_ride_screen.dart';
import '../ride/ride_search_map_screen.dart';
import 'trip_status_screen.dart';

class MyRidesPassengerScreen extends StatefulWidget {
  const MyRidesPassengerScreen({super.key});

  @override
  State<MyRidesPassengerScreen> createState() => _MyRidesPassengerScreenState();
}

class _MyRidesPassengerScreenState extends State<MyRidesPassengerScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RideProvider>().loadMyRidesPassenger();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Widget _statusPill(String label, Color color, Color bg) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child, required int index}) {
    return AnimatedBuilder(
      listenable: _slideController,
      builder: (context, _) {
        final delay = (index * 0.1).clamp(0.0, 0.6);
        final animValue = Curves.easeOutCubic.transform(
          ((_slideController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 40 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowColor,
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),
            // Header with animation
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: FadeTransition(
                opacity: _fadeController,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.3),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _fadeController,
                    curve: Curves.easeOut,
                  )),
                  child: Text('My Rides', style: AppTextStyles.h1),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tab filters with animation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildTabFilters(),
            ),

            const SizedBox(height: 20),

            // Ride cards list
            Expanded(
              child: Consumer<RideProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final rides = provider.myRidesPassenger.where((ride) {
                    if (_selectedTab == 0) return true;
                    if (_selectedTab == 1) {
                      return ride.status == RideStatus.active ||
                          ride.status == RideStatus.pending ||
                          ride.status == RideStatus.confirmed;
                    }
                    return ride.status == RideStatus.completed;
                  }).toList();

                  if (rides.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: provider.loadMyRidesPassenger,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      physics: const BouncingScrollPhysics(),
                      itemCount: rides.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final ride = rides[index];
                        return _sectionCard(
                          index: index,
                          child: GestureDetector(
                            onTap: () => _openTripDetails(ride),
                            child: _buildRideCard(ride),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car_outlined,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text('No rides found',
              style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('Looking for a ride? Search now!',
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildRideCard(RideModel ride) {
    if (ride.status == RideStatus.confirmed || ride.status == RideStatus.active) {
      return _buildConfirmedRideCard(ride);
    } else if (ride.status == RideStatus.pending) {
      return _buildPendingRideCard(ride);
    } else {
      return _buildCompletedRideCard(ride);
    }
  }

  Widget _buildTabFilters() {
    final tabs = ['All', 'Upcoming', 'Completed'];
    return Row(
      children: List.generate(tabs.length, (index) {
        final isActive = _selectedTab == index;
        return Padding(
          padding: EdgeInsets.only(right: index < tabs.length - 1 ? 10 : 0),
          child: GestureDetector(
            onTap: () => setState(() => _selectedTab = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: isActive ? AppColors.primaryGradient : null,
                color: isActive ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: isActive ? null : Border.all(color: AppColors.border),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                tabs[index],
                style: AppTextStyles.labelMedium.copyWith(
                  color: isActive ? Colors.white : AppColors.textSecondary,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildConfirmedRideCard(RideModel ride) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Route + status
        Row(
          children: [
            Expanded(
              child: Text('${ride.from} → ${ride.to}', style: AppTextStyles.h3),
            ),
            _statusPill(ride.status.toString().split('.').last.toUpperCase(), AppColors.teal, AppColors.tealBg),
          ],
        ),
        const SizedBox(height: 10),

        // Meta
        Row(
          children: [
            Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(ride.time, style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text('${ride.driverName} · ${ride.carModel}', style: AppTextStyles.caption),
            const SizedBox(width: 14),
            _statusPill(ride.bookingMode == BookingMode.fcfs ? 'FCFS' : 'REQUEST', AppColors.teal, AppColors.tealBg),
          ],
        ),

        const SizedBox(height: 14),

        // Info notice with animation
        _buildNoticeCard(
          icon: Icons.info_outline,
          text: 'Driver has not started the ride yet. Live location will be available once started.',
          color: AppColors.warning,
          bgColor: AppColors.warningBg,
          borderColor: AppColors.warningBorder,
        ),

        const SizedBox(height: 14),

        // Action row with animated buttons
        Row(
          children: [
            Expanded(
              child: _buildPrimaryButton(
                icon: Icons.share_outlined,
                label: 'Share Ride',
                onPressed: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const ShareRideScreen(),
                      transitionsBuilder: (_, animation, __, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            _buildOutlinedButton(
              icon: Icons.chat_bubble_outline,
              label: 'Chat',
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const ChatScreen(),
                    transitionsBuilder: (_, animation, __, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.1),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            _buildDangerButton(
              label: 'Cancel',
              onPressed: () => _showCancelDialog(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPendingRideCard(RideModel ride) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${ride.from} → ${ride.to}', style: AppTextStyles.h3),
            ),
            _statusPill('Pending', AppColors.warning, AppColors.warningBg),
          ],
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(ride.time, style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text('${ride.driverName} · ${ride.carModel}', style: AppTextStyles.caption),
            const SizedBox(width: 14),
            _statusPill('REQUEST', AppColors.warning, AppColors.warningBg),
          ],
        ),

        const SizedBox(height: 14),

        _buildNoticeCard(
          icon: Icons.hourglass_top_rounded,
          text: 'Awaiting driver approval',
          color: AppColors.warning,
          bgColor: AppColors.warningBg,
          borderColor: AppColors.warningBorder,
        ),

        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          height: 44,
          child: TextButton(
            onPressed: () => _showCancelDialog(),
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel Request',
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.danger),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedRideCard(RideModel ride) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${ride.from} → ${ride.to}', style: AppTextStyles.h3),
            ),
            _statusPill('Completed', AppColors.success, AppColors.successBg),
          ],
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(ride.time, style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text('${ride.driverName} · ${ride.carModel}', style: AppTextStyles.caption),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                const SizedBox(width: 2),
                Text(ride.driverRating.toString(), style: AppTextStyles.labelMedium),
              ],
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _buildOutlinedButton(
                icon: Icons.replay_rounded,
                label: 'Book Again',
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const RideSearchMapScreen(),
                      transitionsBuilder: (_, animation, __, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: child,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildOutlinedButton(
                icon: Icons.receipt_outlined,
                label: 'Receipt',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _showReceiptSheet();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNoticeCard({
    required IconData icon,
    required String text,
    required Color color,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: color,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 44,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 16),
          label: Text(label, style: AppTextStyles.buttonSmall),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutlinedButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 14),
        label: Text(
          label,
          style: AppTextStyles.buttonSmall.copyWith(color: AppColors.textSecondary),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildDangerButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 44,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          side: BorderSide(color: AppColors.danger),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.buttonSmall.copyWith(color: AppColors.danger),
        ),
      ),
    );
  }

  void _showReceiptSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 28),

            // Receipt header
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.success,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Receipt', style: AppTextStyles.h2),
                      Text(
                        'Powai → Lower Parel',
                        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Receipt details
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildReceiptRow('Date', 'Yesterday, 8:00 AM'),
                  const SizedBox(height: 16),
                  _buildReceiptRow('Driver', 'Amit P.'),
                  const SizedBox(height: 16),
                  _buildReceiptRow('Vehicle', 'Hyundai Creta'),
                  const SizedBox(height: 16),
                  _buildReceiptRow('Distance', '12.4 km'),
                  const SizedBox(height: 16),
                  _buildReceiptRow('Duration', '28 mins'),
                  const SizedBox(height: 20),
                  Container(
                    height: 1,
                    color: AppColors.border,
                  ),
                  const SizedBox(height: 20),
                  _buildReceiptRow('Ride Share', '₹135', isTotal: true),
                  const SizedBox(height: 12),
                  _buildReceiptRow('Platform Fee', '₹15', isTotal: true),
                  const SizedBox(height: 20),
                  Container(
                    height: 1,
                    color: AppColors.border,
                  ),
                  const SizedBox(height: 20),
                  _buildReceiptRow('Total Paid', '₹150', isTotal: true, isFinal: true),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        // TODO: Add download receipt functionality
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.download_outlined, size: 18),
                      label: Text('Download'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        // TODO: Add share receipt functionality
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.share_outlined, size: 18),
                      label: Text('Share'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openTripDetails(RideModel ride) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const TripStatusScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isTotal = false, bool isFinal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.labelMedium.copyWith(
                  fontWeight: isFinal ? FontWeight.w700 : FontWeight.w500,
                  color: isFinal ? AppColors.textPrimary : AppColors.textSecondary,
                )
              : AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: isTotal
              ? AppTextStyles.labelMedium.copyWith(
                  fontWeight: isFinal ? FontWeight.w700 : FontWeight.w600,
                  color: isFinal ? AppColors.primary : AppColors.textPrimary,
                )
              : AppTextStyles.body.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }

  void _showCancelDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cancel_outlined,
                color: AppColors.error,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            Text('Cancel Ride?', style: AppTextStyles.h2),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to cancel this ride? This action cannot be undone.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text('Yes, Cancel Ride', style: AppTextStyles.button),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Keep Ride',
                  style: AppTextStyles.button.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Animated builder helper
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required Listenable listenable,
    required this.builder,
    this.child,
  }) : super(listenable: listenable);

  @override
  Widget build(BuildContext context) => builder(context, child);
}
