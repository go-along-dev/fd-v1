import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/ride_provider.dart';
import '../ride/ride_search_map_screen.dart';

class PostRideScreen extends StatefulWidget {
  final String? fromAddress;
  final String? toAddress;
  final DateTime? date;
  final TimeOfDay? time;

  const PostRideScreen({
    super.key,
    this.fromAddress,
    this.toAddress,
    this.date,
    this.time,
  });

  @override
  State<PostRideScreen> createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen>
    with SingleTickerProviderStateMixin {
  String _fromLocation = '';
  String _toLocation = '';
  double? _srcLat;
  double? _srcLng;
  double? _dstLat;
  double? _dstLng;
  int _selectedSeats = 2;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _rideType = 'fcfs';
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _fromLocation = widget.fromAddress ?? '';
    _toLocation = widget.toAddress ?? '';
    _selectedDate = widget.date ?? DateTime.now();
    _selectedTime = widget.time ?? const TimeOfDay(hour: 9, minute: 0);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _fetchFareIfReady() {
    if (_fromLocation.isNotEmpty && _toLocation.isNotEmpty && _srcLat != null && _dstLat != null) {
      context.read<RideProvider>().fetchFareEstimate(
        srcLat: _srcLat!,
        srcLng: _srcLng!,
        dstLat: _dstLat!,
        dstLng: _dstLng!,
        seats: _selectedSeats,
        mileageKmpl: 15.0, // Default configurable mileage
      );
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }

  Future<void> _pickFromLocation() async {
    final Map<String, dynamic>? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RideSearchMapScreen(isFrom: true),
      ),
    );
    if (result != null) {
      setState(() {
        _fromLocation = result['address'] as String;
        _srcLat = result['lat'] as double;
        _srcLng = result['lon'] as double;
      });
      _fetchFareIfReady();
    }
  }

  Future<void> _pickToLocation() async {
    final Map<String, dynamic>? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RideSearchMapScreen(isFrom: false),
      ),
    );
    if (result != null) {
      setState(() {
        _toLocation = result['address'] as String;
        _dstLat = result['lat'] as double;
        _dstLng = result['lon'] as double;
      });
      _fetchFareIfReady();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access provider to confirm it's available
    context.read<RideProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  _buildBackButton(),
                  const SizedBox(width: 14),
                  Text('Post a Ride', style: AppTextStyles.h1),
                ],
              ),
            ),

            // Scrollable form content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // From / To location inputs (tappable cards)
                    _buildAnimated(
                      delay: 0.0,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppTheme.rLg),
                          boxShadow: AppTheme.shadowSm,
                        ),
                        child: Column(
                          children: [
                            // From card
                            GestureDetector(
                              onTap: _pickFromLocation,
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                                    ),
                                    child: const Icon(Icons.trip_origin_rounded, size: 18, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      _fromLocation.isEmpty ? 'From - pickup location' : _fromLocation,
                                      style: AppTextStyles.body.copyWith(
                                        color: _fromLocation.isEmpty
                                            ? AppColors.textTertiary
                                            : AppColors.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.edit_outlined, size: 16, color: AppColors.textTertiary),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const SizedBox(width: 17),
                                  Column(
                                    children: List.generate(3, (i) => Container(
                                      width: 2,
                                      height: 4,
                                      margin: const EdgeInsets.symmetric(vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.3),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    )),
                                  ),
                                ],
                              ),
                            ),
                            // To card
                            GestureDetector(
                              onTap: _pickToLocation,
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.errorBg,
                                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                                    ),
                                    child: const Icon(Icons.location_on_rounded, size: 18, color: AppColors.error),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      _toLocation.isEmpty ? 'To - drop-off location' : _toLocation,
                                      style: AppTextStyles.body.copyWith(
                                        color: _toLocation.isEmpty
                                            ? AppColors.textTertiary
                                            : AppColors.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.edit_outlined, size: 16, color: AppColors.textTertiary),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Date and Time pickers
                    _buildAnimated(
                      delay: 0.1,
                      child: Row(
                        children: [
                          Expanded(
                            child: _pickerCard(
                              label: 'Date',
                              icon: Icons.calendar_today_rounded,
                              value: _formatDate(_selectedDate),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(const Duration(days: 30)),
                                  builder: (ctx, child) => Theme(
                                    data: Theme.of(ctx).copyWith(
                                      colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary),
                                    ),
                                    child: child!,
                                  ),
                                );
                                if (picked != null) setState(() => _selectedDate = picked);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _pickerCard(
                              label: 'Time',
                              icon: Icons.access_time_rounded,
                              value: _formatTime(_selectedTime),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: _selectedTime,
                                  builder: (ctx, child) => Theme(
                                    data: Theme.of(ctx).copyWith(
                                      colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary),
                                    ),
                                    child: child!,
                                  ),
                                );
                                if (picked != null) setState(() => _selectedTime = picked);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Ride Type selector
                    _buildAnimated(
                      delay: 0.15,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ride Type', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              // FCFS card
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _rideType = 'fcfs'),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppTheme.rMd),
                                      border: Border.all(
                                        color: _rideType == 'fcfs'
                                            ? AppColors.primary
                                            : AppColors.border,
                                        width: _rideType == 'fcfs' ? 2 : 1,
                                      ),
                                      boxShadow: _rideType == 'fcfs'
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: 0.25),
                                                blurRadius: 12,
                                                spreadRadius: 1,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : AppTheme.shadowSm,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(AppTheme.rSm),
                                          ),
                                          child: const Icon(
                                            Icons.flash_on_rounded,
                                            size: 20,
                                            color: Colors.orange,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'FCFS',
                                          style: AppTextStyles.labelLarge.copyWith(
                                            color: _rideType == 'fcfs'
                                                ? AppColors.primary
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Instant booking',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Request Based card
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _rideType = 'request'),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppTheme.rMd),
                                      border: Border.all(
                                        color: _rideType == 'request'
                                            ? AppColors.primary
                                            : AppColors.border,
                                        width: _rideType == 'request' ? 2 : 1,
                                      ),
                                      boxShadow: _rideType == 'request'
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: 0.25),
                                                blurRadius: 12,
                                                spreadRadius: 1,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : AppTheme.shadowSm,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: Colors.blue.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(AppTheme.rSm),
                                          ),
                                          child: const Icon(
                                            Icons.pending_actions_rounded,
                                            size: 20,
                                            color: Colors.blue,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Request Based',
                                          style: AppTextStyles.labelLarge.copyWith(
                                            color: _rideType == 'request'
                                                ? AppColors.primary
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'You approve each request',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Available Seats
                    _buildAnimated(
                      delay: 0.2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Available Seats', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Row(
                            children: List.generate(4, (index) {
                              final seatNum = index + 1;
                              final isSelected = _selectedSeats == seatNum;
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedSeats = seatNum),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 56,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: isSelected ? AppColors.primaryGradient : null,
                                      color: isSelected ? null : AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                                      border: isSelected
                                          ? null
                                          : Border.all(color: AppColors.border),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$seatNum',
                                        style: AppTextStyles.h3.copyWith(
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Fare display
                    _buildAnimated(
                      delay: 0.3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Calculated Fare', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Consumer<RideProvider>(
                            builder: (context, provider, _) {
                              if (provider.fareLoading) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              final fare = provider.fareEstimate;
                              if (fare == null) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: const Text('Select pick-up and drop-off to see fare.'),
                                );
                              }
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Distance: ${fare.formattedDistance}', style: AppTextStyles.body),
                                    const SizedBox(height: 12),
                                    Text('Per Seat: ${fare.formattedPerSeat}',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                                    Text('Total: ${fare.formattedTotal}',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 4),
                                    Text('Pay cash to driver after ride',
                                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Vehicle info display
                    _buildAnimated(
                      delay: 0.4,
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
                              children: [
                                const Icon(Icons.directions_car_rounded, size: 20, color: AppColors.primary),
                                const SizedBox(width: 10),
                                Text('Vehicle Info', style: AppTextStyles.h3),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _vehicleInfoRow('Model', 'Honda City 2022'),
                            const SizedBox(height: 8),
                            _vehicleInfoRow('Plate', 'KA 01 MN 4567'),
                            const SizedBox(height: 8),
                            _vehicleInfoRow('Colour', 'White'),
                            const SizedBox(height: 8),
                            _vehicleInfoRow('Type', 'Sedan'),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Post Ride button
                    _buildAnimated(
                      delay: 0.5,
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(AppTheme.rMd),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_srcLat == null || _dstLat == null) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select locations first')));
                                return;
                              }
                              
                              final deptTime = DateTime(
                                _selectedDate.year,
                                _selectedDate.month,
                                _selectedDate.day,
                                _selectedTime.hour,
                                _selectedTime.minute,
                              );
                              
                              try {
                                await context.read<RideProvider>().createRide(
                                  sourceAddress: _fromLocation,
                                  sourceLat: _srcLat!,
                                  sourceLng: _srcLng!,
                                  destAddress: _toLocation,
                                  destLat: _dstLat!,
                                  destLng: _dstLng!,
                                  departureTime: deptTime,
                                  totalSeats: _selectedSeats,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Ride posted successfully!', style: AppTextStyles.button),
                                    backgroundColor: AppColors.primary,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rSm)),
                                  ),
                                );
                                Navigator.of(context).pop();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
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
                            child: Text('Post Ride', style: AppTextStyles.buttonLarge),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickerCard({
    required String label,
    required IconData icon,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyles.labelLarge.copyWith(fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _vehicleInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimated({required double delay, required Widget child}) {
    return AnimatedBuilder(
      listenable: _animController,
      builder: (context, ch) {
        final value = Curves.easeOutCubic.transform(
          ((_animController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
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
    required super.listenable,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) => builder(context, child);
}
