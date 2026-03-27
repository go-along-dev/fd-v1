import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import '../chat/chat_screen.dart';
import 'post_ride_screen.dart';
import 'driver_ride_detail_screen.dart';

class MyRidesDriverScreen extends StatefulWidget {
  const MyRidesDriverScreen({super.key});

  @override
  State<MyRidesDriverScreen> createState() => _MyRidesDriverScreenState();
}

class _MyRidesDriverScreenState extends State<MyRidesDriverScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  final Set<String> _pausedRideIds = <String>{};
  final Set<String> _startedRideIds = <String>{};
  final Set<String> _apiLoadingRideIds = <String>{};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RideProvider>().loadMyRides();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rideProvider = context.watch<RideProvider>();
    final postedRides = rideProvider.myRides;
    final activeRides =
        postedRides.where((r) => r.status == RideStatus.active || r.status == RideStatus.inProgress).toList();
    final completedRides =
        postedRides.where((r) => r.status == RideStatus.completed).toList();
    final cancelledRides = <RideModel>[];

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
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('My Posted Rides', style: AppTextStyles.h1),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const PostRideScreen()),
                          );
                        },
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(AppTheme.rFull),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add_rounded,
                                  size: 18, color: Colors.white),
                              const SizedBox(width: 6),
                              Text('Post New', style: AppTextStyles.buttonSmall),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tab bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.rFull),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: AppTextStyles.tabLabel,
                      unselectedLabelStyle: AppTextStyles.tabLabel,
                      tabs: const [
                        Tab(text: 'Active'),
                        Tab(text: 'Completed'),
                        Tab(text: 'Cancelled'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Tab views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildRidesList(activeRides, 'active'),
                      _buildRidesList(completedRides, 'completed'),
                      _buildEmptyState(cancelledRides, 'cancelled'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRidesList(
      List<RideModel> rides, String type) {
    if (rides.isEmpty) {
      return _buildEmptyState(rides, type);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 400 + (index * 100)),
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
           child: _buildRideCard(ride, type),
        );
      },
    );
  }

  Widget _buildEmptyState(List<RideModel> rides, String type) {
    if (rides.isNotEmpty) return _buildRidesList(rides, type);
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
              type == 'cancelled'
                  ? Icons.cancel_outlined
                  : Icons.directions_car_outlined,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No rides posted yet. Post your first ride!',
            style: AppTextStyles.h3,
          ),
        ],
      ),
    );
  }

  Widget _buildRideCard(
      RideModel ride, String type) {
    final isActive = type == 'active';
    final isCompleted = type == 'completed';
    final isInProgress =
        ride.status == RideStatus.inProgress || _startedRideIds.contains(ride.id);
    final isPaused = _pausedRideIds.contains(ride.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverRideDetailScreen(ride: ride),
                ),
              );
            },
            child: Column(
              children: [
                // Route + status
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          // Route dots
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
                              ..._dashedDots(),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.error.withValues(alpha: 0.3),
                                      width: 2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ride.from,
                                    style: AppTextStyles.body.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w500)),
                                const SizedBox(height: 12),
                                Text(ride.to,
                                    style: AppTextStyles.body.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _statusPill(ride.status),
                  ],
                ),

                const SizedBox(height: 12),

                // Meta row
                Row(
                  children: [
                    _infoChip(Icons.access_time_rounded, ride.time),
                    const SizedBox(width: 12),
                    _infoChip(Icons.event_seat_rounded,
                        '${ride.bookedSeats}/${ride.totalSeats} booked'),
                    const SizedBox(width: 12),
                    if (ride.tollAmount != null)
                      _infoChip(
                          Icons.toll_rounded, 'Toll \u20B9${ride.tollAmount!.toInt()}'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Price tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.rFull),
            ),
            child: Text(
              '\u20B9${ride.earnings?.toInt() ?? 0} per seat',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryDark),
            ),
          ),

          // Completed earnings
          if (isCompleted && ride.earnings != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ride earnings',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.success, fontWeight: FontWeight.w500)),
                  Text('\u20B9${ride.earnings!.toInt()}',
                      style: AppTextStyles.price.copyWith(color: AppColors.success)),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Action buttons
           if (isActive && !isInProgress)
             Row(
               children: [
                 Expanded(
                   child: _pillButton(
                     label: 'Start Ride',
                     icon: Icons.play_arrow_rounded,
                     gradient: true,
                     loading: _apiLoadingRideIds.contains(ride.id),
                      onTap: () {
                        if (_apiLoadingRideIds.contains(ride.id)) return;
                        setState(() => _startedRideIds.add(ride.id));
                        final rideProvider = context.read<RideProvider>();
                        setState(() => _apiLoadingRideIds.add(ride.id));
                        rideProvider.departRide(ride.id).whenComplete(() {
                          if (!mounted) return;
                          setState(() => _apiLoadingRideIds.remove(ride.id));
                          ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(
                             content: Text('Started ride to ${ride.to}'),
                             backgroundColor: AppColors.success,
                           ),
                         );
                        });
                     },
                   ),
                 ),
                 const SizedBox(width: 10),
                 _outlineButton(
                   label: 'Chat',
                   icon: Icons.chat_bubble_outline_rounded,
                   onTap: () {
                     Navigator.of(context).push(
                       MaterialPageRoute(builder: (_) => const ChatScreen()),
                     );
                   },
                 ),
               ],
             ),
           if (isInProgress)
             Row(
               children: [
                 Expanded(
                   child: _pillButton(
                     label: isPaused ? 'Resume Ride' : 'Pause Ride',
                     icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                     gradient: false,
                     onTap: () {
                       setState(() {
                         if (isPaused) {
                           _pausedRideIds.remove(ride.id);
                         } else {
                           _pausedRideIds.add(ride.id);
                         }
                       });
                     },
                   ),
                 ),
                 const SizedBox(width: 10),
                 Expanded(
                   child: _pillButton(
                     label: 'Finish Ride',
                     icon: Icons.flag_rounded,
                     gradient: true,
                     loading: _apiLoadingRideIds.contains(ride.id),
                      onTap: () {
                        if (_apiLoadingRideIds.contains(ride.id)) return;
                        _startedRideIds.remove(ride.id);
                        _pausedRideIds.remove(ride.id);
                        final rideProvider = context.read<RideProvider>();
                        setState(() => _apiLoadingRideIds.add(ride.id));
                        rideProvider.completeRide(ride.id).whenComplete(() {
                          if (!mounted) return;
                          setState(() => _apiLoadingRideIds.remove(ride.id));
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(
                             content: Text('Ride to ${ride.to} marked completed'),
                             backgroundColor: AppColors.success,
                           ),
                         );
                        });
                     },
                   ),
                 ),
               ],
             ),
         if (isCompleted)
             SizedBox(
               width: double.infinity,
               child: _outlineButton(
                label: 'View Chat',
                icon: Icons.chat_bubble_outline_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ChatScreen()),
                  );
                },
              ),
             ),
        ],
      ),
    );
  }

  Widget _statusPill(RideStatus status) {
    Color color;
    Color bg;
    String label;

    switch (status) {
      case RideStatus.active:
        color = AppColors.primary;
        bg = AppColors.primarySurface;
        label = 'Active';
        break;
      case RideStatus.inProgress:
        color = AppColors.warning;
        bg = AppColors.warningBg;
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
        color = AppColors.primary;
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.rFull),
      ),
      child: Text(label,
          style: AppTextStyles.labelSmall
              .copyWith(color: color, letterSpacing: 0)),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.caption),
      ],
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

  Widget _pillButton({
    required String label,
    required IconData icon,
    required bool gradient,
    bool loading = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          gradient: gradient ? AppColors.primaryGradient : null,
          color: gradient ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rFull),
          boxShadow: gradient
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: gradient ? Colors.white : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: AppTextStyles.button.copyWith(
                      color: gradient ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rFull),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label,
                style: AppTextStyles.button
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
