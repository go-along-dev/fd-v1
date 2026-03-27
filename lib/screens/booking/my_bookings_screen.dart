import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar.dart';
import '../chat/chat_screen.dart';
import '../rides/trip_status_screen.dart';
import 'booking_screen.dart';

import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/payment_provider.dart';
import '../../models/booking.dart';
import '../../utils/error_handler.dart';

enum BookingStatus { all, upcoming, completed, cancelled }



class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late AnimationController _filterController;

  BookingStatus _selectedFilter = BookingStatus.all;

  List<BookingModel> _getFilteredBookings(List<BookingModel> all) {
    if (_selectedFilter == BookingStatus.all) {
      return all;
    }
    return all.where((b) {
      if (_selectedFilter == BookingStatus.upcoming) return b.status == 'confirmed';
      if (_selectedFilter == BookingStatus.completed) return b.status == 'completed';
      if (_selectedFilter == BookingStatus.cancelled) return b.status == 'cancelled';
      return false;
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _filterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadMyBookings();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _filterController.dispose();
    super.dispose();
  }

  void _onFilterTap(BookingStatus filter) {
    HapticFeedback.selectionClick();
    setState(() => _selectedFilter = filter);
    _slideController.reset();
    _slideController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<BookingProvider>(
          builder: (context, provider, child) {
            final bookings = _getFilteredBookings(provider.myBookings);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(bookings.length),

                // Filter chips
                _buildFilterChips(),

                const SizedBox(height: 16),

                // Bookings list
                Expanded(
                  child: provider.loading 
                      ? const Center(child: CircularProgressIndicator()) 
                      : bookings.isEmpty
                        ? _buildEmptyState()
                        : _buildBookingsList(bookings),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(int count) {
    return AnimatedBuilder(
      listenable: _fadeController,
      builder: (context, child) {
        final fadeValue = Curves.easeOut.transform(_fadeController.value);
        return Opacity(
          opacity: fadeValue,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - fadeValue)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppTheme.shadowSm,
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('My Bookings', style: AppTextStyles.h1),
                  const Spacer(),
                  // Booking count badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      (BookingStatus.all, 'All', Icons.list_rounded),
      (BookingStatus.upcoming, 'Upcoming', Icons.schedule_rounded),
      (BookingStatus.completed, 'Completed', Icons.check_circle_outline_rounded),
      (BookingStatus.cancelled, 'Cancelled', Icons.cancel_outlined),
    ];

    return AnimatedBuilder(
      listenable: _fadeController,
      builder: (context, _) {
        final fadeValue = Curves.easeOut.transform(
          ((_fadeController.value - 0.2) / 0.8).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: fadeValue,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - fadeValue)),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: filters.map((filter) {
                  final isActive = _selectedFilter == filter.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => _onFilterTap(filter.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: isActive ? AppColors.primaryGradient : null,
                          color: isActive ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppTheme.rFull),
                          border: isActive
                              ? null
                              : Border.all(color: AppColors.border, width: 1.5),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              filter.$3,
                              size: 16,
                              color: isActive ? Colors.white : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              filter.$2,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: isActive ? Colors.white : AppColors.textSecondary,
                                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingsList(List<BookingModel> bookings) {
    return RefreshIndicator(
      onRefresh: () => context.read<BookingProvider>().loadMyBookings(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        physics: const BouncingScrollPhysics(),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          return _buildAnimatedBookingCard(
            index: index,
            booking: bookings[index],
          );
        },
      ),
    );
  }

  Widget _buildAnimatedBookingCard({
    required int index,
    required BookingModel booking,
  }) {
    return AnimatedBuilder(
      listenable: _slideController,
      builder: (context, _) {
        final delay = (index * 0.12).clamp(0.0, 0.5);
        final animValue = Curves.easeOutCubic.transform(
          ((_slideController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 50 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _buildBookingCard(booking),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (booking.isConfirmed) {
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
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Route + Status
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          booking.pickupAddress ?? 'Pick-up Location',
                          style: AppTextStyles.h3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          'Drop-off Location',
                          style: AppTextStyles.h3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _buildStatusPill(booking.status),
              ],
            ),

            const SizedBox(height: 14),

            // Driver info row
            Row(
              children: [
                AppAvatar(
                  initial: 'D',
                  size: 42,
                  backgroundColor: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Driver Assigned', style: AppTextStyles.labelLarge),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: AppColors.star),
                          const SizedBox(width: 4),
                          Text(
                            '4.8',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textPrimary,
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
                          Text(
                            'Ride Vehicle',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\u20B9${booking.fareAmount.toInt()}',
                      style: AppTextStyles.price.copyWith(fontSize: 18),
                    ),
                    Text(
                      '${booking.seatsBooked} seat${booking.seatsBooked > 1 ? 's' : ''}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Meta info chips
            Row(
              children: [
                _buildMetaChip(Icons.calendar_today_rounded, '${booking.createdAt.day}/${booking.createdAt.month}/${booking.createdAt.year}'),
                const SizedBox(width: 8),
                _buildMetaChip(Icons.access_time_rounded, '${booking.createdAt.hour}:${booking.createdAt.minute.toString().padLeft(2, '0')}'),
                const SizedBox(width: 8),
                _buildMetaChip(Icons.straighten_rounded, '${booking.partialDistanceKm?.toStringAsFixed(1) ?? '--'} km'),
              ],
            ),

            // Action buttons based on status
            if (booking.isConfirmed) ...[
              const SizedBox(height: 16),
              Container(
                height: 1,
                color: AppColors.border,
              ),
              const SizedBox(height: 14),
              _buildUpcomingActions(booking),
            ],

            if (booking.isCompleted) ...[
              const SizedBox(height: 16),
              Container(
                height: 1,
                color: AppColors.border,
              ),
              const SizedBox(height: 14),
              _buildCompletedActions(booking),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    late Color bgColor;
    late Color textColor;
    late String label;
    late IconData icon;

    switch (status) {
      case 'confirmed':
        bgColor = AppColors.tealBg;
        textColor = AppColors.teal;
        label = 'Confirmed';
        icon = Icons.schedule_rounded;
        break;
      case 'completed':
        bgColor = AppColors.successBg;
        textColor = AppColors.success;
        label = 'Completed';
        icon = Icons.check_circle_rounded;
        break;
      case 'cancelled':
        bgColor = AppColors.errorBg;
        textColor = AppColors.error;
        label = 'Cancelled';
        icon = Icons.cancel_rounded;
        break;
      default:
        bgColor = AppColors.surfaceVariant;
        textColor = AppColors.textSecondary;
        label = status.toUpperCase();
        icon = Icons.list_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textTertiary),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingActions(BookingModel booking) {
    return Row(
      children: [
        // View Trip button
        Expanded(
          child: _buildActionButton(
            icon: Icons.map_outlined,
            label: 'Track',
            isPrimary: true,
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => const TripStatusScreen(),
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
        const SizedBox(width: 10),
        // Chat button
        _buildIconButton(
          icon: Icons.chat_bubble_outline_rounded,
          onTap: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => ChatScreen(bookingId: booking.id),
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
        const SizedBox(width: 10),
        // Cancel button
        _buildIconButton(
          icon: Icons.close_rounded,
          isDanger: true,
          onTap: () => _showCancelDialog(booking),
        ),
      ],
    );
  }

  Widget _buildCompletedActions(BookingModel booking) {
    return Row(
      children: [
        // Book Again button
        Expanded(
          child: _buildActionButton(
            icon: Icons.replay_rounded,
            label: 'Book Again',
            isPrimary: true,
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => BookingScreen(
                    from: booking.pickupAddress ?? 'Pick-up Location',
                    to: 'Drop-off Location',
                    driverName: 'Driver Assigned',
                    driverInitial: 'D',
                    driverRating: 4.8,
                    carModel: 'Ride Vehicle',
                    carPlate: 'MH 01 AB 1234',
                    pricePerSeat: booking.fareAmount,
                  ),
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
        const SizedBox(width: 10),
        // Receipt / Pay Now button
        Expanded(
          child: _buildActionButton(
            icon: booking.isPaid ? Icons.receipt_outlined : Icons.payments_outlined,
            label: booking.isPaid ? 'Receipt' : 'Pay Now \u20B9${booking.fareAmount.toInt()}',
            isPrimary: false,
            loading: !booking.isPaid && context.watch<PaymentProvider>().loading,
            onTap: () async {
              if (!booking.isPaid) {
                final auth = context.read<AuthProvider>();
                final payment = context.read<PaymentProvider>();
                final bookingProvider = context.read<BookingProvider>();
                payment.initialize(
                  onSuccess: (PaymentSuccessResponse r) async {
                    await payment.verifyPayment(
                      orderId: r.orderId!,
                      paymentId: r.paymentId!,
                      signature: r.signature!,
                    );
                    if (!mounted) return;
                    showSuccessSnackbar(context, 'Payment successful! ✅');
                    await bookingProvider.loadMyBookings();
                  },
                  onError: (PaymentFailureResponse r) =>
                      showErrorSnackbar(context, 'Payment failed: ${r.message}'),
                  onWallet: (_) {},
                );
                await payment.initiatePayment(
                  bookingId: booking.id,
                  userPhone: auth.currentUser!.phone,
                  userName: auth.currentUser!.name,
                );
                return;
              }

              _showReceiptSheet(booking);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isPrimary,
    bool loading = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        if (loading) return;
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          gradient: isPrimary ? AppColors.primaryGradient : null,
          color: isPrimary ? null : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: isPrimary ? Colors.white : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: isPrimary ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDanger ? AppColors.errorBg : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: isDanger
              ? Border.all(color: AppColors.errorBorder)
              : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDanger ? AppColors.error : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;
    IconData icon;

    switch (_selectedFilter) {
      case BookingStatus.upcoming:
        message = 'No upcoming bookings';
        icon = Icons.schedule_rounded;
        break;
      case BookingStatus.completed:
        message = 'No completed rides yet';
        icon = Icons.check_circle_outline_rounded;
        break;
      case BookingStatus.cancelled:
        message = 'No cancelled bookings';
        icon = Icons.cancel_outlined;
        break;
      case BookingStatus.all:
        message = 'No bookings yet. Find a ride! 🚗';
        icon = Icons.directions_car_outlined;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Book a ride to get started!',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.rFull),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_rounded, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('Find a Ride', style: AppTextStyles.button),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BookingModel booking) {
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
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 28),
            // Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cancel_outlined,
                color: AppColors.error,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text('Cancel Booking?', style: AppTextStyles.h2),
            const SizedBox(height: 10),
            Text(
              'Are you sure you want to cancel your ride from ${booking.pickupAddress ?? 'Pick-up Location'} to Drop-off Location?',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            // Cancel button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.pop(context);
                  context.read<BookingProvider>().cancelBooking(booking.id);
                  // Show snackbar
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Booking cancelled successfully'),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text('Yes, Cancel Booking', style: AppTextStyles.button),
              ),
            ),
            const SizedBox(height: 12),
            // Keep button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.border, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Keep Booking',
                  style: AppTextStyles.button.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptSheet(BookingModel booking) {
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
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            // Receipt header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trip Receipt', style: AppTextStyles.h2),
                      Text(
                        'Booking ID: #${booking.id}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Route
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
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
                        height: 24,
                        color: AppColors.primary,
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryDark,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.pickupAddress ?? 'Pick-up Location', style: AppTextStyles.labelLarge),
                        const SizedBox(height: 16),
                        Text('Drop-off Location', style: AppTextStyles.labelLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Receipt details
            _buildReceiptRow('Date', '${booking.createdAt.day}/${booking.createdAt.month}/${booking.createdAt.year}'),
            _buildReceiptRow('Time', '${booking.createdAt.hour}:${booking.createdAt.minute.toString().padLeft(2, '0')}'),
            _buildReceiptRow('Driver', 'Driver Assigned'),
            _buildReceiptRow('Vehicle', 'Ride Vehicle'),
            _buildReceiptRow('Distance', '${booking.partialDistanceKm?.toStringAsFixed(1) ?? '--'} km'),
            _buildReceiptRow('Seats', '${booking.seatsBooked}'),
            const SizedBox(height: 12),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Amount', style: AppTextStyles.labelLarge),
                Text(
                  '\u20B9${booking.fareAmount.toInt()}',
                  style: AppTextStyles.price,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Actions
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(color: AppColors.border),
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
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: const Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.body),
          Text(
            value,
            style: AppTextStyles.labelMedium,
          ),
        ],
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
    required super.listenable,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) => builder(context, child);
}
