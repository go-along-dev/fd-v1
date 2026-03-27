import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../../models/ride.dart';
import '../ride/ride_search_map_screen.dart';
import '../booking/booking_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with TickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // User's current location (would come from location service in production)
  final String _userLocation = 'Mumbai';

  // ignore: unused_element
  List<_RidePost> get _posts => [
    _RidePost(
      userName: 'Rahul K.',
      initial: 'R',
      avatarColor: AppColors.primary,
      timeAgo: '5 min ago',
      from: _userLocation,
      to: 'BKC',
      spots: 2,
      price: 120,
      description: 'Leaving in 30 min. AC car, music friendly.',
      isVerified: true,
      rating: 4.8,
    ),
    _RidePost(
      userName: 'Sneha M.',
      initial: 'S',
      avatarColor: const Color(0xFF0F6B8E),
      timeAgo: '12 min ago',
      from: _userLocation,
      to: 'Pune',
      spots: 3,
      price: 450,
      description: 'Daily commute, happy to share! Prefer UPI.',
      isVerified: true,
      rating: 4.9,
    ),
    _RidePost(
      userName: 'Amit P.',
      initial: 'A',
      avatarColor: const Color(0xFF6B3E8E),
      timeAgo: '20 min ago',
      from: _userLocation,
      to: 'Thane',
      spots: 4,
      price: 80,
      description: 'Innova with lots of space. Pet-friendly ride.',
      isVerified: false,
      rating: 4.5,
    ),
    _RidePost(
      userName: 'Priya D.',
      initial: 'P',
      avatarColor: const Color(0xFFE91E63),
      timeAgo: '35 min ago',
      from: _userLocation,
      to: 'Nashik',
      spots: 1,
      price: 650,
      description: 'Quick ride, leaving sharp at 9 AM. Highway ride.',
      isVerified: true,
      rating: 4.7,
    ),
    _RidePost(
      userName: 'Karan S.',
      initial: 'K',
      avatarColor: const Color(0xFFFF6F00),
      timeAgo: '1 hr ago',
      from: _userLocation,
      to: 'Lonavala',
      spots: 3,
      price: 350,
      description: 'Weekend trip! Flexible on pickup point.',
      isVerified: true,
      rating: 4.6,
    ),
  ];

  @override
  void initState() {
    super.initState();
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
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    HapticFeedback.mediumImpact();
    await context.read<RideProvider>().searchRides(
          srcLat: 0.0,
          srcLng: 0.0,
          dstLat: 0.0,
          dstLng: 0.0,
          date: DateTime.now().toIso8601String().split('T').first,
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
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top),
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rides Near You', style: AppTextStyles.h1),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'From $_userLocation',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (context, animation, secondaryAnimation) =>
                                  const RideSearchMapScreen(),
                              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(AppTheme.rMd),
                            boxShadow: AppTheme.shadowSm,
                          ),
                          child: Icon(Icons.search, size: 20, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showFilterSheet(context);
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(AppTheme.rMd),
                            boxShadow: AppTheme.shadowSm,
                          ),
                          child: Icon(Icons.tune_rounded, size: 20, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildFilterChip('All', true),
                      _buildFilterChip('Nearby', false),
                      _buildFilterChip('Today', false),
                      _buildFilterChip('This Week', false),
                      _buildFilterChip('Long Distance', false),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Feed list
                Expanded(
                  child: Consumer<RideProvider>(
                    builder: (context, provider, child) {
                      if (provider.loading && provider.searchResults.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (provider.searchResults.isEmpty) {
                        return const Center(child: Text('No rides available nearby'));
                      }

                      return RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: _onRefresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          physics: const BouncingScrollPhysics(),
                          itemCount: provider.searchResults.length,
                          itemBuilder: (context, index) {
                            final ride = provider.searchResults[index];
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: _buildPostCardFromRide(ride),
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
        ),
      ),
    );
  }

  Widget _buildPostCardFromRide(RideModel ride) {
    return _buildPostCard(
      _RidePost(
        userName: ride.driverName,
        initial: ride.driverInitial,
        avatarColor: ride.driverAvatarColor ?? AppColors.primary,
        timeAgo: ride.time,
        from: ride.from,
        to: ride.to,
        spots: ride.totalSeats - ride.bookedSeats,
        price: 0, // Should be in RideModel if available
        description: 'Ride with ${ride.driverName}',
        isVerified: true,
        rating: ride.driverRating,
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            border: isSelected ? null : Border.all(color: AppColors.border),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.chipLabel.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostCard(_RidePost post) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const BookingScreen(),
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
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppTheme.shadowMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User row
            Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: post.avatarColor,
                      child: Text(
                        post.initial,
                        style: AppTextStyles.buttonLarge.copyWith(color: Colors.white),
                      ),
                    ),
                    if (post.isVerified)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(post.userName, style: AppTextStyles.labelLarge),
                          const SizedBox(width: 8),
                          Icon(Icons.star_rounded, size: 14, color: AppColors.star),
                          const SizedBox(width: 2),
                          Text(
                            post.rating.toString(),
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(post.timeAgo, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                // Price tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  child: Text(
                    '₹${post.price}',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Route description
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySurface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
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
                      Container(
                        width: 2,
                        height: 20,
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.from,
                          style: AppTextStyles.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          post.to,
                          style: AppTextStyles.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Description
            Text(post.description, style: AppTextStyles.body),
            const SizedBox(height: 14),
            // Bottom row: spots + action buttons
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_seat, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 5),
                      Text(
                        '${post.spots} spots left',
                        style: AppTextStyles.chipLabel,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Saved ${post.userName}\'s ride'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.rMd),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: Icon(
                      Icons.bookmark_outline_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const BookingScreen(),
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
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      'Book Now',
                      style: AppTextStyles.buttonSmall,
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

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          MediaQuery.of(context).padding.bottom + 24,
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
            const SizedBox(height: 24),
            Text('Filter Rides', style: AppTextStyles.h2),
            const SizedBox(height: 24),
            // Filter options would go here
            Text('Coming Soon', style: AppTextStyles.body),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RidePost {
  final String userName;
  final String initial;
  final Color avatarColor;
  final String timeAgo;
  final String from;
  final String to;
  final int spots;
  final int price;
  final String description;
  final bool isVerified;
  final double rating;

  const _RidePost({
    required this.userName,
    required this.initial,
    required this.avatarColor,
    required this.timeAgo,
    required this.from,
    required this.to,
    required this.spots,
    required this.price,
    required this.description,
    required this.isVerified,
    required this.rating,
  });
}
