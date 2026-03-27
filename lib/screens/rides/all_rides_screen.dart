import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import 'driver_ride_detail_screen.dart';

class AllRidesScreen extends StatefulWidget {
  const AllRidesScreen({super.key});

  @override
  State<AllRidesScreen> createState() => _AllRidesScreenState();
}

class _AllRidesScreenState extends State<AllRidesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  List<RideModel> _filteredRides(List<RideModel> all) {
    switch (_selectedTab) {
      case 1:
        return all
            .where((r) =>
                r.status == RideStatus.active ||
                r.status == RideStatus.inProgress)
            .toList();
      case 2:
        return all
            .where((r) => r.status == RideStatus.completed)
            .toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rideProvider = context.watch<RideProvider>();
    final allRides = rideProvider.postedRides;
    final rides = _filteredRides(allRides);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top),

                // AppBar row
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius:
                                BorderRadius.circular(AppTheme.rMd),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 17,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text('All Rides', style: AppTextStyles.h1),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.rFull),
                        ),
                        child: Text(
                          '${allRides.length} total',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryDark,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tab pills
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius:
                          BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: Row(
                      children: [
                        _tabPill(0, 'All'),
                        _tabPill(1, 'Active'),
                        _tabPill(2, 'Completed'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Ride list
                Expanded(
                  child: rides.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(20, 0, 20, 120),
                          itemCount: rides.length,
                          itemBuilder: (context, index) {
                            final ride = rides[index];
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(
                                  milliseconds: 350 + (index * 80)),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildRideCard(ride),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabPill(int index, String label) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedTab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.tabLabel.copyWith(
                color: isSelected
                    ? Colors.white
                    : AppColors.textSecondary,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRideCard(RideModel ride) {
    final seatsLeft = ride.totalSeats - ride.bookedSeats;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DriverRideDetailScreen(ride: ride),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Route row + status pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Dot column
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          ..._dashedDots(),
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    AppColors.error.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      // Route labels
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ride.from,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              ride.to,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _statusPill(ride.status),
              ],
            ),

            const SizedBox(height: 14),

            // Divider
            Divider(height: 1, color: AppColors.borderLight),

            const SizedBox(height: 14),

            // Meta info row
            Row(
              children: [
                _infoChip(Icons.access_time_rounded, ride.time),
                const SizedBox(width: 14),
                _infoChip(Icons.event_seat_rounded,
                    '$seatsLeft seat${seatsLeft == 1 ? '' : 's'} left'),
                const Spacer(),
                if (ride.earnings != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius:
                          BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.currency_rupee_rounded,
                            size: 12, color: AppColors.success),
                        Text(
                          '${ride.earnings!.toInt()}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.success,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _dashedDots() {
    return List.generate(3, (i) {
      return Container(
        width: 2,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(1),
        ),
      );
    });
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 5),
        Text(text, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _statusPill(RideStatus status) {
    Color color;
    Color bg;
    String label;

    switch (status) {
      case RideStatus.active:
        color = AppColors.primaryDark;
        bg = AppColors.primarySurface;
        label = 'Active';
        break;
      case RideStatus.inProgress:
        color = AppColors.primaryDark;
        bg = AppColors.primarySurface;
        label = 'In Progress';
        break;
      case RideStatus.completed:
        color = AppColors.success;
        bg = AppColors.successBg;
        label = 'Completed';
        break;
      case RideStatus.pending:
        color = AppColors.warning;
        bg = AppColors.warningBg;
        label = 'Pending';
        break;
      case RideStatus.confirmed:
        color = AppColors.primaryDark;
        bg = AppColors.primarySurface;
        label = 'Confirmed';
        break;
      case RideStatus.cancelled:
        color = AppColors.error;
        bg = AppColors.error.withValues(alpha: 0.1);
        label = 'Cancelled';
        break;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.rFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall
            .copyWith(color: color, letterSpacing: 0),
      ),
    );
  }

  Widget _buildEmptyState() {
    final labels = ['rides', 'active rides', 'completed rides'];
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.directions_car_outlined,
              size: 38,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text('No rides found', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'Your ${labels[_selectedTab]} will appear here.',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
