import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../models/ride.dart';
import '../../models/ride_request.dart';
import '../chat/chat_screen.dart';

class RideTripDetailScreen extends StatefulWidget {
  final RideModel ride;
  final List<RideRequest> passengers;
  final bool isDriver;

  const RideTripDetailScreen({
    super.key,
    required this.ride,
    required this.passengers,
    this.isDriver = true,
  });

  @override
  State<RideTripDetailScreen> createState() => _RideTripDetailScreenState();
}

class _RideTripDetailScreenState extends State<RideTripDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String get _statusLabel {
    switch (widget.ride.status) {
      case RideStatus.active: return 'Active';
      case RideStatus.inProgress: return 'In Progress';
      case RideStatus.completed: return 'Completed';
      case RideStatus.pending: return 'Pending';
      case RideStatus.confirmed: return 'Confirmed';
    }
  }

  Color get _statusColor {
    switch (widget.ride.status) {
      case RideStatus.active:
      case RideStatus.confirmed: return AppColors.primary;
      case RideStatus.inProgress: return AppColors.info;
      case RideStatus.completed: return AppColors.success;
      case RideStatus.pending: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(context),
              SliverToBoxAdapter(child: _buildRouteCard()),
              SliverToBoxAdapter(child: _buildDetailsCard()),
              if (widget.isDriver) SliverToBoxAdapter(child: _buildPassengersSection()),
              if (!widget.isDriver) SliverToBoxAdapter(child: _buildDriverCard()),
              SliverToBoxAdapter(child: _buildActionsSection()),
              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppTheme.rFull),
                        ),
                        child: Text(_statusLabel,
                            style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.ride.time,
                        style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${widget.ride.from} → ${widget.ride.to}',
                    style: AppTextStyles.h2.copyWith(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.ride.time,
                    style: AppTextStyles.body.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Route', style: AppTextStyles.labelSmall),
            const SizedBox(height: 16),
            Row(
              children: [
                Column(
                  children: [
                    Container(
                      width: 12, height: 12,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    ...List.generate(4, (_) => Container(
                      width: 2, height: 6,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    )),
                    Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.ride.from,
                          style: AppTextStyles.labelLarge),
                      const SizedBox(height: 4),
                      Text('Pickup point', style: AppTextStyles.caption),
                      const SizedBox(height: 20),
                      Text(widget.ride.to,
                          style: AppTextStyles.labelLarge),
                      const SizedBox(height: 4),
                      Text('Drop-off point', style: AppTextStyles.caption),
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

  Widget _buildDetailsCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ride Details', style: AppTextStyles.labelSmall),
            const SizedBox(height: 14),
            _detailRow(Icons.access_time_rounded, 'Departure', widget.ride.time),
            _detailRow(Icons.event_seat_rounded, 'Seats Booked',
                '${widget.ride.bookedSeats} of ${widget.ride.totalSeats}'),
            _detailRow(Icons.currency_rupee_rounded, 'Price per Seat',
                '₹${(widget.ride.earnings ?? 120).toInt()}'),
            if (widget.ride.earnings != null)
              _detailRow(Icons.account_balance_wallet_rounded, 'Total Earnings',
                  '₹${widget.ride.earnings!.toInt()}', highlight: true),
            if (widget.ride.tollAmount != null)
              _detailRow(Icons.toll_rounded, 'Toll Charges',
                  '₹${widget.ride.tollAmount!.toInt()}'),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: highlight ? AppColors.primarySurface : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppTheme.rSm),
            ),
            child: Icon(icon, size: 18,
                color: highlight ? AppColors.primary : AppColors.textTertiary),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(
            value,
            style: highlight
                ? AppTextStyles.labelLarge.copyWith(color: AppColors.primary)
                : AppTextStyles.labelMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildPassengersSection() {
    final mockPassengers = [
      _PassengerInfo('Priya S.', 'P', const Color(0xFFE91E63), '★ 4.9'),
      _PassengerInfo('Rahul M.', 'R', AppColors.primary, '★ 4.7'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Passengers', style: AppTextStyles.labelSmall),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  child: Text(
                    '${mockPassengers.length} booked',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...mockPassengers.map((p) => _buildPassengerRow(p)),
          ],
        ),
      ),
    );
  }

  Widget _buildPassengerRow(_PassengerInfo p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: p.color.withValues(alpha: 0.15),
            child: Text(p.initial,
                style: AppTextStyles.labelMedium.copyWith(color: p.color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppTextStyles.labelMedium),
                const SizedBox(height: 2),
                Text('Passenger', style: AppTextStyles.caption),
              ],
            ),
          ),
          Text(p.rating,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.star)),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatScreen()),
              );
            },
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.rSm),
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded,
                  size: 16, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text('A',
                  style: AppTextStyles.h3.copyWith(color: AppColors.primary)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Abhinav Kumar', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: AppColors.star),
                      const SizedBox(width: 4),
                      Text('4.8 · Driver',
                          style: AppTextStyles.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Swift Dzire · KA 01 AB 1234',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                ),
                child: const Icon(Icons.chat_bubble_outline_rounded,
                    size: 20, color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatScreen()),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: const Text('Open Ride Chat'),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.isDriver && widget.ride.status == RideStatus.active)
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ride cancelled')),
                  );
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.cancel_outlined, size: 18, color: AppColors.error),
                label: const Text('Cancel Ride',
                    style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PassengerInfo {
  final String name;
  final String initial;
  final Color color;
  final String rating;
  _PassengerInfo(this.name, this.initial, this.color, this.rating);
}
