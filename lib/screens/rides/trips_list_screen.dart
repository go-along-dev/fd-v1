import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import '../booking/booking_screen.dart';

class TripsListScreen extends StatefulWidget {
  const TripsListScreen({super.key});

  @override
  State<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends State<TripsListScreen>
    with TickerProviderStateMixin {
  int _activeFilter = 0;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _listAnimController;
  bool _isRefreshing = false;

  final List<String> _filters = ['All', 'Today', 'This Week'];

  @override
  void initState() {
    super.initState();
    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 800));
    _listAnimController.reset();
    _listAnimController.forward();
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final rideProvider = context.watch<RideProvider>();
    final rides = rideProvider.availableRides;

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
                    child: Text('Find Rides', style: AppTextStyles.h1),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppTheme.rMd),
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppTheme.shadowSm,
                    ),
                    child: Icon(Icons.tune_rounded, size: 20, color: AppColors.dark),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppTheme.shadowSm,
                ),
                child: TextField(
                  controller: _searchController,
                  style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search by route...',
                    hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.darkLight, size: 22),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Filter chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final isActive = _activeFilter == index;
                  return GestureDetector(
                    onTap: () => setState(() => _activeFilter = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: isActive ? AppColors.primaryGradient : null,
                        color: isActive ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppTheme.rFull),
                        border: isActive
                            ? null
                            : Border.all(color: AppColors.border),
                        boxShadow: isActive ? AppTheme.shadowSm : null,
                      ),
                      child: Text(
                        _filters[index],
                        style: AppTextStyles.chipLabel.copyWith(
                          color: isActive ? Colors.white : AppColors.textSecondary,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Ride cards list
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: rides.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final ride = rides[index];
                    return _buildAnimatedRideCard(ride, index);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedRideCard(RideModel ride, int index) {
    return AnimatedBuilder(
      listenable: _listAnimController,
      builder: (context, child) {
        final delay = (index * 0.15).clamp(0.0, 0.6);
        final animValue = Curves.easeOutCubic.transform(
          ((_listAnimController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 30 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: child,
          ),
        );
      },
      child: _buildRideCard(ride),
    );
  }

  Widget _buildRideCard(RideModel ride) {
    final seatsLeft = ride.totalSeats - ride.bookedSeats;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        children: [
          // Driver info row
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: (ride.driverAvatarColor ?? AppColors.primary).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                ),
                child: Center(
                  child: Text(
                    ride.driverInitial,
                    style: AppTextStyles.h3.copyWith(
                      color: ride.driverAvatarColor ?? AppColors.primary,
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
                    Text(ride.driverName, style: AppTextStyles.labelLarge),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: AppColors.star),
                        const SizedBox(width: 3),
                        Text(
                          '${ride.driverRating}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '\u00B7  ${ride.carModel}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Price tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                ),
                child: Text(
                  '\u20B9${ride.earnings?.toInt() ?? 120}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Route visualization
          Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  _dashedLine(),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.3), width: 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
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
                    ),
                    const SizedBox(height: 18),
                    Text(
                      ride.to,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Time, seats, distance row
          Row(
            children: [
              _infoChip(Icons.access_time_rounded, ride.time),
              const SizedBox(width: 14),
              _seatsAvailableBadge(seatsLeft),
              const SizedBox(width: 14),
              _infoChip(Icons.route_rounded, ride.distance),
            ],
          ),

          const SizedBox(height: 16),

          // Book button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (ride.bookingMode == BookingMode.fcfs) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BookingScreen(
                        from: ride.from,
                        to: ride.to,
                        driverName: ride.driverName,
                        driverInitial: ride.driverInitial,
                        driverRating: ride.driverRating,
                        carModel: ride.carModel,
                        carPlate: ride.carPlate,
                        time: ride.time,
                        pricePerSeat: ride.earnings ?? 120,
                        availableSeats: ride.totalSeats - ride.bookedSeats,
                        distance: ride.distance,
                      )),
                    );
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BookingScreen(
                        from: ride.from,
                        to: ride.to,
                        driverName: ride.driverName,
                        driverInitial: ride.driverInitial,
                        driverRating: ride.driverRating,
                        carModel: ride.carModel,
                        carPlate: ride.carPlate,
                        time: ride.time,
                        pricePerSeat: ride.earnings ?? 120,
                        availableSeats: ride.totalSeats - ride.bookedSeats,
                        distance: ride.distance,
                        isRequestMode: true,
                      )),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                  ),
                ),
                child: Text('Book', style: AppTextStyles.button),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seatsAvailableBadge(int seatsLeft) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: seatsLeft > 1 ? AppColors.successBg : AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppTheme.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_seat_rounded,
            size: 13,
            color: seatsLeft > 1 ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(width: 4),
          Text(
            '$seatsLeft left',
            style: AppTextStyles.caption.copyWith(
              color: seatsLeft > 1 ? AppColors.success : AppColors.warning,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _dashedLine() {
    return Column(
      children: List.generate(4, (i) {
        return Container(
          width: 2,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
      ),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Listenable listenable,
    required this.builder,
    this.child,
  }) : super(listenable: listenable);

  @override
  Widget build(BuildContext context) => builder(context, child);
}
