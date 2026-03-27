import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../widgets/avatar.dart';
import '../rides/ride_booked_screen.dart';
import '../rides/ride_requested_screen.dart';

class BookingScreen extends StatefulWidget {
  final String? rideId;
  final String from;
  final String to;
  final String driverName;
  final String driverInitial;
  final double driverRating;
  final String carModel;
  final String carPlate;
  final String time;
  final double pricePerSeat;
  final int availableSeats;
  final String distance;
  /// If true, the confirm button says "Request Ride" and leads to RideRequestedScreen
  final bool isRequestMode;

  const BookingScreen({
    super.key,
    this.rideId,
    this.from = 'Andheri',
    this.to = 'BKC',
    this.driverName = 'Rahul Sharma',
    this.driverInitial = 'R',
    this.driverRating = 4.8,
    this.carModel = 'Honda City',
    this.carPlate = 'MH 01 AB 1234',
    this.time = 'Today, 9:00 AM',
    this.pricePerSeat = 120,
    this.availableSeats = 3,
    this.distance = '12 km',
    this.isRequestMode = false,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  int _selectedSeats = 1;
  int _selectedPaymentMethod = 0; // 0: Wallet, 1: UPI/Card, 2: Cash
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _slideAnimation = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  double get _totalPrice => widget.pricePerSeat * _selectedSeats;

  void _handleBooking() async {
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    // Simulate booking process
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    setState(() => _isLoading = false);

    // Navigate to confirmation screen (request vs FCFS)
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.isRequestMode
            ? const RideRequestedScreen()
            : const RideBookedScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.15),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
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
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top),
            // Header
            _buildHeader(),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Ride details card
                    _buildAnimatedCard(
                      index: 0,
                      child: _buildRideDetailsCard(),
                    ),

                    const SizedBox(height: 20),

                    // Seat selection section
                    _buildAnimatedCard(
                      index: 1,
                      child: _buildSeatSelectionCard(),
                    ),

                    const SizedBox(height: 20),

                    // Payment method section
                    _buildAnimatedCard(
                      index: 2,
                      child: _buildPaymentMethodCard(),
                    ),

                    const SizedBox(height: 20),

                    // Price summary
                    _buildAnimatedCard(
                      index: 3,
                      child: _buildPriceSummaryCard(),
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Bottom booking button
      bottomSheet: _buildBottomBookingButton(),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      listenable: _fadeController,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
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
                const Spacer(),
                Text('Book Ride', style: AppTextStyles.h2),
                const Spacer(),
                const SizedBox(width: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedCard({required int index, required Widget child}) {
    return AnimatedBuilder(
      listenable: _slideController,
      builder: (context, _) {
        final delay = (index * 0.15).clamp(0.0, 0.6);
        final animValue = Curves.easeOutCubic.transform(
          ((_slideController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildRideDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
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
          // Driver info row
          Row(
            children: [
              AppAvatar(
                initial: widget.driverInitial,
                size: 52,
                backgroundColor: AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.driverName, style: AppTextStyles.h3),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                        const SizedBox(width: 4),
                        Text(
                          widget.driverRating.toString(),
                          style: AppTextStyles.labelMedium,
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.carModel,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Call button
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  // Call driver
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.phone_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Divider
          Container(
            height: 1,
            color: AppColors.border,
          ),

          const SizedBox(height: 18),

          // Route visualization
          _buildRouteVisualization(),

          const SizedBox(height: 18),

          // Meta info row
          Row(
            children: [
              _buildMetaChip(Icons.access_time_rounded, widget.time),
              const SizedBox(width: 10),
              _buildMetaChip(Icons.straighten_rounded, widget.distance),
              const SizedBox(width: 10),
              _buildMetaChip(Icons.directions_car_outlined, widget.carPlate),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteVisualization() {
    return Row(
      children: [
        // Route dots and line
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryLight, width: 2),
              ),
            ),
            Container(
              width: 2,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        // Route text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.from,
                style: AppTextStyles.labelLarge,
              ),
              const SizedBox(height: 22),
              Text(
                widget.to,
                style: AppTextStyles.labelLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetaChip(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                style: AppTextStyles.caption,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatSelectionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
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
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_seat_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select Seats', style: AppTextStyles.h3),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.availableSeats} seats available',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Seat selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.availableSeats, (index) {
              final seatNumber = index + 1;
              final isSelected = seatNumber <= _selectedSeats;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedSeats = seatNumber);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  width: 56,
                  height: 56,
                  margin: EdgeInsets.only(
                    right: index < widget.availableSeats - 1 ? 12 : 0,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected ? null : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.border, width: 1.5),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.event_seat_rounded,
                      size: 26,
                      color: isSelected ? Colors.white : AppColors.textTertiary,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 16),

          // Seat count indicator
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: ValueKey(_selectedSeats),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$_selectedSeats seat${_selectedSeats > 1 ? 's' : ''} selected',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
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
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text('Payment Method', style: AppTextStyles.h3),
            ],
          ),

          const SizedBox(height: 18),

          // Payment options
          _buildPaymentOption(
            index: 0,
            icon: Icons.account_balance_wallet_rounded,
            iconBg: AppColors.primarySurface,
            iconColor: AppColors.primary,
            title: 'GoAlong Wallet',
            subtitle: 'Balance: \u20B91,250',
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            index: 1,
            icon: Icons.credit_card_rounded,
            iconBg: AppColors.infoBg,
            iconColor: AppColors.info,
            title: 'UPI / Card',
            subtitle: 'Pay via UPI, Debit or Credit Card',
          ),
          const SizedBox(height: 12),
          _buildPaymentOption(
            index: 2,
            icon: Icons.payments_rounded,
            iconBg: AppColors.warningBg,
            iconColor: AppColors.warning,
            title: 'Cash',
            subtitle: 'Pay cash to driver',
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required int index,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedPaymentMethod == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedPaymentMethod = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon box
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.borderDark,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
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
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text('Price Summary', style: AppTextStyles.h3),
            ],
          ),

          const SizedBox(height: 18),

          // Price breakdown
          _buildPriceRow(
            'Price per seat',
            '\u20B9${widget.pricePerSeat.toInt()}',
          ),
          const SizedBox(height: 10),
          _buildPriceRow(
            'Number of seats',
            'x $_selectedSeats',
          ),
          const SizedBox(height: 10),
          _buildPriceRow(
            'Convenience fee',
            '\u20B910',
            isSubtle: true,
          ),

          const SizedBox(height: 14),

          // Divider
          Container(
            height: 1,
            color: AppColors.border,
          ),

          const SizedBox(height: 14),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: AppTextStyles.labelLarge,
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  '\u20B9${(_totalPrice + 10).toInt()}',
                  key: ValueKey(_totalPrice),
                  style: AppTextStyles.price,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isSubtle = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            color: isSubtle ? AppColors.textTertiary : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSubtle ? AppColors.textTertiary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBookingButton() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Price display
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total', style: AppTextStyles.bodySmall),
              const SizedBox(height: 2),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  '\u20B9${(_totalPrice + 10).toInt()}',
                  key: ValueKey(_totalPrice),
                  style: AppTextStyles.price.copyWith(fontSize: 24),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // Book button
          Expanded(
            child: GestureDetector(
              onTap: _isLoading ? null : _handleBooking,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  gradient: _isLoading ? null : AppColors.primaryGradient,
                  color: _isLoading ? AppColors.primaryMuted : null,
                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                  boxShadow: _isLoading
                      ? null
                      : [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: Center(
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              widget.isRequestMode ? 'Request Ride' : 'Confirm Booking',
                              style: AppTextStyles.buttonLarge,
                            ),
                          ],
                        ),
                ),
              ),
            ),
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
    required Listenable listenable,
    required this.builder,
    this.child,
  }) : super(listenable: listenable);

  @override
  Widget build(BuildContext context) => builder(context, child);
}
