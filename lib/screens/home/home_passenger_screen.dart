import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import '../ride/ride_search_map_screen.dart';
import '../rides/trips_list_screen.dart';
import '../booking/booking_screen.dart';
import '../notifications/notifications_screen.dart';

class HomePassengerScreen extends StatefulWidget {
  const HomePassengerScreen({super.key});

  @override
  State<HomePassengerScreen> createState() => _HomePassengerScreenState();
}

class _HomePassengerScreenState extends State<HomePassengerScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Search form state
  String? _fromAddress;
  String? _toAddress;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _numPersons = 1;

  final List<Map<String, String>> _popularRoutes = [
    {'from': 'Andheri', 'to': 'BKC', 'rides': '24 rides/day'},
    {'from': 'Bandra', 'to': 'Powai', 'rides': '18 rides/day'},
    {'from': 'Thane', 'to': 'Lower Parel', 'rides': '15 rides/day'},
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeController.forward();
    _slideController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RideProvider>().searchRides(
            srcLat: 0.0,
            srcLng: 0.0,
            dstLat: 0.0,
            dstLng: 0.0,
            date: DateTime.now().toIso8601String().split('T').first,
          );
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _pickAddress({required bool isFrom}) async {
    final result = await Navigator.push<dynamic>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            RideSearchMapScreen(isFrom: isFrom),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
      ),
    );
    if (result != null && mounted) {
      if (result is Map) {
        setState(() {
          if (isFrom) {
            _fromAddress = result['address'] as String;
          } else {
            _toAddress = result['address'] as String;
          }
        });
      } else if (result is String) {
        setState(() {
          if (isFrom) {
            _fromAddress = result;
          } else {
            _toAddress = result;
          }
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _searchRides() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TripsListScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openRideDetail(RideModel ride) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            BookingScreen(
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
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
      ),
    );
  }

  void _openPopularRoute(String from, String to) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TripsListScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: MediaQuery.of(context).padding.top),
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildSearchCard(),
                  const SizedBox(height: 28),
                  _buildAvailableRides(),
                  const SizedBox(height: 28),
                  _buildPopularRoutes(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.rMd),
            ),
            child: Center(
              child: Text(
                'A',
                style: AppTextStyles.h2.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text('Where to, Abhinav?', style: AppTextStyles.h2),
              ],
            ),
          ),
          // Notification bell
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const NotificationsScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, -0.1),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        )),
                        child: child,
                      ),
                    );
                  },
                ),
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                boxShadow: AppTheme.shadowSm,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 22,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Search Card with full form ────────────────────────────────────
  Widget _buildSearchCard() {
    final isToday = _selectedDate.year == DateTime.now().year &&
        _selectedDate.month == DateTime.now().month &&
        _selectedDate.day == DateTime.now().day;
    final dateText = isToday ? 'Today' : DateFormat('dd MMM').format(_selectedDate);
    final timeText = _selectedTime.format(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: AppTheme.shadowMd,
        ),
        child: Column(
          children: [
            // From field
            _buildLocationField(
              icon: Icons.trip_origin_rounded,
              iconColor: AppColors.primary,
              hint: 'Starting from...',
              value: _fromAddress,
              onTap: () => _pickAddress(isFrom: true),
            ),

            // Dotted line connector
            Padding(
              padding: const EdgeInsets.only(left: 19),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 2,
                  height: 20,
                  color: AppColors.border,
                ),
              ),
            ),

            // To field
            _buildLocationField(
              icon: Icons.location_on_rounded,
              iconColor: AppColors.error,
              hint: 'Where are you heading?',
              value: _toAddress,
              onTap: () => _pickAddress(isFrom: false),
            ),

            const SizedBox(height: 16),

            // Date, Time, Persons row
            Row(
              children: [
                // Date picker
                Expanded(
                  child: _buildCompactPicker(
                    icon: Icons.calendar_today_rounded,
                    label: dateText,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 10),
                // Time picker
                Expanded(
                  child: _buildCompactPicker(
                    icon: Icons.access_time_rounded,
                    label: timeText,
                    onTap: _pickTime,
                  ),
                ),
                const SizedBox(width: 10),
                // Number of persons
                Expanded(
                  child: _buildPersonsPicker(),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Search Ride button
            SizedBox(
              width: double.infinity,
              height: 50,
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
                child: ElevatedButton.icon(
                  onPressed: _searchRides,
                  icon: const Icon(Icons.search_rounded, size: 20),
                  label: Text('Search Ride', style: AppTextStyles.buttonLarge),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.rMd),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField({
    required IconData icon,
    required Color iconColor,
    required String hint,
    String? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value ?? hint,
                style: value != null
                    ? AppTextStyles.body.copyWith(color: AppColors.textPrimary)
                    : AppTextStyles.body.copyWith(color: AppColors.textTertiary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (value != null)
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (icon == Icons.trip_origin_rounded) {
                      _fromAddress = null;
                    } else {
                      _toAddress = null;
                    }
                  });
                },
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactPicker({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.rSm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.chipLabel.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonsPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              if (_numPersons > 1) setState(() => _numPersons--);
            },
            child: Icon(
              Icons.remove_circle_outline_rounded,
              size: 20,
              color: _numPersons > 1 ? AppColors.primary : AppColors.border,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Icon(Icons.person_rounded, size: 14, color: AppColors.primary),
                Text(
                  '$_numPersons',
                  style: AppTextStyles.chipLabel.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (_numPersons < 6) setState(() => _numPersons++);
            },
            child: Icon(
              Icons.add_circle_outline_rounded,
              size: 20,
              color: _numPersons < 6 ? AppColors.primary : AppColors.border,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Available Rides ───────────────────────────────────────────────
  Widget _buildAvailableRides() {
    final rides = context.watch<RideProvider>();
    final available = rides.searchResults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available Rides', style: AppTextStyles.h3),
              GestureDetector(
                onTap: _searchRides,
                child: Text(
                  'See all',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (available.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.rLg),
                boxShadow: AppTheme.shadowMd,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: AppColors.textTertiary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 10),
                  Text('No rides available', style: AppTextStyles.body),
                  const SizedBox(height: 4),
                  Text(
                    'Search for rides to see results',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          )
        else
          ...available.take(3).map((ride) => Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
                child: GestureDetector(
                  onTap: () => _openRideDetail(ride),
                  child: _buildAvailableRideCard(ride),
                ),
              )),
      ],
    );
  }

  Widget _buildAvailableRideCard(RideModel ride) {
    final seatsLeft = ride.totalSeats - ride.bookedSeats;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver info row
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: (ride.driverAvatarColor ?? AppColors.primary)
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    ride.driverInitial,
                    style: AppTextStyles.labelLarge.copyWith(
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
                        ...List.generate(5, (i) {
                          return Icon(
                            i < ride.driverRating.floor()
                                ? Icons.star_rounded
                                : (i < ride.driverRating
                                    ? Icons.star_half_rounded
                                    : Icons.star_outline_rounded),
                            size: 14,
                            color: AppColors.star,
                          );
                        }),
                        const SizedBox(width: 4),
                        Text(
                          ride.driverRating.toString(),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (ride.rideCount != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '\u00B7 ${ride.rideCount} rides',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (ride.earnings != null)
                Text(
                  '\u20B9${ride.earnings!.toStringAsFixed(0)}',
                  style: AppTextStyles.price.copyWith(fontSize: 18),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Route: From → To
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  ride.from,
                  style: AppTextStyles.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  ride.to,
                  style: AppTextStyles.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date, Time, Seats, Car info
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(
                DateFormat('dd MMM').format(DateTime.now()),
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(width: 12),
              Icon(Icons.access_time_rounded, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text(ride.time, style: AppTextStyles.bodySmall),
              const SizedBox(width: 12),
              Icon(Icons.event_seat_outlined, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('$seatsLeft left', style: AppTextStyles.bodySmall),
              const Spacer(),
              // Car type chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                ),
                child: Text(
                  ride.carType,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Popular Routes ────────────────────────────────────────────────
  Widget _buildPopularRoutes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Popular Routes', style: AppTextStyles.h3),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            itemCount: _popularRoutes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final route = _popularRoutes[index];
              return _buildPopularRouteCard(
                from: route['from']!,
                to: route['to']!,
                rides: route['rides']!,
                gradientIndex: index,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularRouteCard({
    required String from,
    required String to,
    required String rides,
    required int gradientIndex,
  }) {
    final gradients = [
      AppColors.primaryGradient,
      AppColors.darkGradient,
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
      ),
    ];

    return GestureDetector(
      onTap: () => _openPopularRoute(from, to),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradients[gradientIndex % gradients.length],
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  from,
                  style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      to,
                      style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTheme.rFull),
              ),
              child: Text(
                rides,
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
