import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

enum BookingModeType { fcfs, request }

class CreateRideScreen extends StatefulWidget {
  const CreateRideScreen({super.key});

  @override
  State<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends State<CreateRideScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimController;
  late AnimationController _previewAnimController;
  late Animation<double> _previewSlideAnim;

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _priceController = TextEditingController(text: '100');
  final TextEditingController _pickupDetailController = TextEditingController();

  final FocusNode _fromFocus = FocusNode();
  final FocusNode _toFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();

  int _selectedSeats = 2;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  BookingModeType _bookingMode = BookingModeType.fcfs;
  bool _showPreview = false;
  bool _isPosting = false;

  // Vehicle info (would come from user profile)
  final _vehicleInfo = const _VehicleInfo(
    model: 'Honda City 2022',
    plate: 'KA 01 MN 4567',
    color: 'White',
    type: 'Sedan',
  );

  @override
  void initState() {
    super.initState();
    _mainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _previewAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _previewSlideAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _previewAnimController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _mainAnimController.dispose();
    _previewAnimController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _priceController.dispose();
    _pickupDetailController.dispose();
    _fromFocus.dispose();
    _toFocus.dispose();
    _priceFocus.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == DateTime(now.year, now.month, now.day)) {
      return 'Today';
    } else if (dateOnly == DateTime(tomorrow.year, tomorrow.month, tomorrow.day)) {
      return 'Tomorrow';
    }

    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }

  bool _validateForm() {
    if (_fromController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter pickup location');
      _fromFocus.requestFocus();
      return false;
    }
    if (_toController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter drop-off location');
      _toFocus.requestFocus();
      return false;
    }
    final price = int.tryParse(_priceController.text) ?? 0;
    if (price <= 0) {
      _showErrorSnackbar('Please enter a valid price');
      _priceFocus.requestFocus();
      return false;
    }
    return true;
  }

  void _showErrorSnackbar(String message) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(message, style: AppTextStyles.button),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.rMd),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showPreviewSheet() {
    if (!_validateForm()) return;
    HapticFeedback.mediumImpact();
    setState(() => _showPreview = true);
    _previewAnimController.forward();
  }

  void _hidePreview() {
    _previewAnimController.reverse().then((_) {
      setState(() => _showPreview = false);
    });
  }

  Future<void> _postRide() async {
    setState(() => _isPosting = true);
    HapticFeedback.heavyImpact();

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() => _isPosting = false);
    _hidePreview();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text('Ride posted successfully!', style: AppTextStyles.button),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.rMd),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );

    Navigator.of(context).pop();
  }

  Future<void> _selectDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    HapticFeedback.selectionClick();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Route input section
                        _buildAnimated(
                          delay: 0.0,
                          child: _buildRouteInputSection(),
                        ),
                        const SizedBox(height: 24),

                        // Date and Time section
                        _buildAnimated(
                          delay: 0.1,
                          child: _buildDateTimeSection(),
                        ),
                        const SizedBox(height: 24),

                        // Seats selection
                        _buildAnimated(
                          delay: 0.2,
                          child: _buildSeatsSection(),
                        ),
                        const SizedBox(height: 24),

                        // Price input
                        _buildAnimated(
                          delay: 0.3,
                          child: _buildPriceSection(),
                        ),
                        const SizedBox(height: 24),

                        // Booking mode selection
                        _buildAnimated(
                          delay: 0.4,
                          child: _buildBookingModeSection(),
                        ),
                        const SizedBox(height: 24),

                        // Vehicle info
                        _buildAnimated(
                          delay: 0.5,
                          child: _buildVehicleInfoSection(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom button bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildAnimated(
              delay: 0.6,
              child: _buildBottomBar(),
            ),
          ),

          // Preview overlay
          if (_showPreview) _buildPreviewOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return _buildAnimated(
      delay: 0.0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            _ScaleButton(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text('Create Ride', style: AppTextStyles.h2),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.rFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Driver',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: 10),
              Text('Route', style: AppTextStyles.h3),
            ],
          ),
          const SizedBox(height: 20),
          // From location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: const Icon(Icons.trip_origin_rounded, size: 18, color: AppColors.primary),
                  ),
                  Container(
                    width: 2,
                    height: 30,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: CustomPaint(
                      painter: _DashedLinePainter(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        vertical: true,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: const Icon(Icons.location_on_rounded, size: 18, color: AppColors.error),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    _buildLocationInput(
                      controller: _fromController,
                      focusNode: _fromFocus,
                      hint: 'From - pickup location',
                      onTap: () => _showLocationPicker(true),
                    ),
                    const SizedBox(height: 16),
                    _buildLocationInput(
                      controller: _toController,
                      focusNode: _toFocus,
                      hint: 'To - drop-off location',
                      onTap: () => _showLocationPicker(false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Pickup point details
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppTheme.rMd),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: AppColors.textTertiary),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _pickupDetailController,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Add pickup details (e.g., Near Metro Exit 2)',
                      hintStyle: AppTextStyles.bodySmall,
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
          border: Border.all(
            color: focusNode.hasFocus ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: AppTextStyles.body,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  controller.clear();
                  setState(() {});
                },
                child: Icon(Icons.close_rounded, size: 18, color: AppColors.textTertiary),
              ),
          ],
        ),
      ),
    );
  }

  void _showLocationPicker(bool isFrom) {
    // This would open a location search/picker screen
    HapticFeedback.lightImpact();
    final locations = [
      'Andheri West, Mumbai',
      'Bandra Kurla Complex, Mumbai',
      'Powai Lake, Mumbai',
      'Malad West, Mumbai',
      'Borivali East, Mumbai',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.6,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    isFrom ? 'Select Pickup Location' : 'Select Drop-off Location',
                    style: AppTextStyles.h3,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: locations.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.borderLight),
                itemBuilder: (ctx, i) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: const Icon(Icons.place_rounded, size: 20, color: AppColors.primary),
                  ),
                  title: Text(locations[i], style: AppTextStyles.labelLarge),
                  onTap: () {
                    if (isFrom) {
                      _fromController.text = locations[i];
                    } else {
                      _toController.text = locations[i];
                    }
                    setState(() {});
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('When', style: AppTextStyles.h3),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ScaleButton(
                onTap: _selectDate,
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
                          const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text('Date', style: AppTextStyles.caption),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(_formatDate(_selectedDate), style: AppTextStyles.labelLarge),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ScaleButton(
                onTap: _selectTime,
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
                          const Icon(Icons.access_time_rounded, size: 18, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Text('Time', style: AppTextStyles.caption),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(_formatTime(_selectedTime), style: AppTextStyles.labelLarge),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSeatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.event_seat_rounded, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Available Seats', style: AppTextStyles.h3),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rLg),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              final seatNum = index + 1;
              final isSelected = _selectedSeats == seatNum;
              return _ScaleButton(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedSeats = seatNum);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  width: 64,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected ? null : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_seat_rounded,
                        size: 20,
                        color: isSelected ? Colors.white : AppColors.textTertiary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$seatNum',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.currency_rupee_rounded, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Price per Seat', style: AppTextStyles.h3),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rLg),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Row(
            children: [
              // Decrement button
              _ScaleButton(
                onTap: () {
                  final current = int.tryParse(_priceController.text) ?? 100;
                  if (current > 10) {
                    _priceController.text = (current - 10).toString();
                    HapticFeedback.selectionClick();
                    setState(() {});
                  }
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                  ),
                  child: Icon(Icons.remove_rounded, color: AppColors.textSecondary),
                ),
              ),
              // Price input
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '\u20B9',
                        style: AppTextStyles.h1.copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(width: 4),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _priceController,
                          focusNode: _priceFocus,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.h1.copyWith(color: AppColors.textPrimary),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(5),
                          ],
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Increment button
              _ScaleButton(
                onTap: () {
                  final current = int.tryParse(_priceController.text) ?? 100;
                  _priceController.text = (current + 10).toString();
                  HapticFeedback.selectionClick();
                  setState(() {});
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                  ),
                  child: const Icon(Icons.add_rounded, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.infoBg,
            borderRadius: BorderRadius.circular(AppTheme.rMd),
            border: Border.all(color: AppColors.infoBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.info),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Suggested price for similar routes: \u20B990 - \u20B9150',
                  style: AppTextStyles.caption.copyWith(color: AppColors.info),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingModeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.how_to_reg_rounded, size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Booking Mode', style: AppTextStyles.h3),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildBookingModeOption(
                mode: BookingModeType.fcfs,
                title: 'FCFS',
                subtitle: 'First Come, First Served',
                icon: Icons.bolt_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildBookingModeOption(
                mode: BookingModeType.request,
                title: 'Request',
                subtitle: 'Approve each booking',
                icon: Icons.handshake_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBookingModeOption({
    required BookingModeType mode,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _bookingMode == mode;
    return _ScaleButton(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _bookingMode = mode);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppTheme.shadowMd : AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.rSm),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded, size: 22, color: AppColors.primary),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.labelLarge.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: 10),
              Text('Vehicle Info', style: AppTextStyles.h3),
              const Spacer(),
              _ScaleButton(
                onTap: () {
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit vehicle coming soon')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  child: Text(
                    'Edit',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _vehicleInfoRow('Model', _vehicleInfo.model),
          const SizedBox(height: 10),
          _vehicleInfoRow('Plate', _vehicleInfo.plate),
          const SizedBox(height: 10),
          _vehicleInfoRow('Color', _vehicleInfo.color),
          const SizedBox(height: 10),
          _vehicleInfoRow('Type', _vehicleInfo.type),
        ],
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
          style: AppTextStyles.labelMedium,
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: _ScaleButton(
        onTap: _showPreviewSheet,
        child: Container(
          height: 58,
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.preview_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text('Preview & Post', style: AppTextStyles.buttonLarge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewOverlay() {
    return AnimatedBuilder(
      animation: _previewAnimController,
      builder: (context, child) {
        return Stack(
          children: [
            // Background overlay
            GestureDetector(
              onTap: _hidePreview,
              child: Container(
                color: Colors.black.withValues(alpha: (1 - _previewSlideAnim.value) * 0.5),
              ),
            ),
            // Sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Transform.translate(
                offset: Offset(0, _previewSlideAnim.value * 600),
                child: _buildPreviewSheet(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPreviewSheet() {
    final price = int.tryParse(_priceController.text) ?? 100;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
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
          const SizedBox(height: 24),
          Text('Ride Preview', style: AppTextStyles.h1),
          const SizedBox(height: 24),

          // Preview card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppTheme.rLg),
            ),
            child: Column(
              children: [
                // Route
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primarySurface, width: 2),
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 30,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.errorBg, width: 2),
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
                            _fromController.text.isEmpty ? 'Pickup location' : _fromController.text,
                            style: AppTextStyles.labelMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 26),
                          Text(
                            _toController.text.isEmpty ? 'Drop-off location' : _toController.text,
                            style: AppTextStyles.labelMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(height: 1, color: AppColors.border),
                const SizedBox(height: 16),
                // Details row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _previewDetail(Icons.calendar_today_rounded, _formatDate(_selectedDate)),
                    _previewDetail(Icons.access_time_rounded, _formatTime(_selectedTime)),
                    _previewDetail(Icons.event_seat_rounded, '$_selectedSeats seats'),
                    _previewDetail(Icons.currency_rupee_rounded, '\u20B9$price'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Booking mode info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.rMd),
            ),
            child: Row(
              children: [
                Icon(
                  _bookingMode == BookingModeType.fcfs ? Icons.bolt_rounded : Icons.handshake_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _bookingMode == BookingModeType.fcfs
                        ? 'Passengers can book instantly'
                        : 'You will approve each booking request',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Post button
          SizedBox(
            width: double.infinity,
            height: 58,
            child: _ScaleButton(
              onTap: _isPosting ? () {} : _postRide,
              child: Container(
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
                child: Center(
                  child: _isPosting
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
                            const Icon(Icons.check_rounded, color: Colors.white, size: 22),
                            const SizedBox(width: 10),
                            Text('Post Ride', style: AppTextStyles.buttonLarge),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Cancel button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton(
              onPressed: _isPosting ? null : _hidePreview,
              child: const Text('Go Back'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewDetail(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 6),
        Text(text, style: AppTextStyles.labelSmall),
      ],
    );
  }

  Widget _buildAnimated({required double delay, required Widget child}) {
    return AnimatedBuilder(
      animation: _mainAnimController,
      builder: (context, ch) {
        final value = Curves.easeOutCubic.transform(
          ((_mainAnimController.value - delay) / (1.0 - delay)).clamp(0.0, 1.0),
        );
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: ch),
        );
      },
      child: child,
    );
  }
}

// ─── Helper Classes ───
class _VehicleInfo {
  final String model;
  final String plate;
  final String color;
  final String type;

  const _VehicleInfo({
    required this.model,
    required this.plate,
    required this.color,
    required this.type,
  });
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final bool vertical;

  _DashedLinePainter({required this.color, this.vertical = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashLength = 4.0;
    const gapLength = 4.0;

    if (vertical) {
      double startY = 0;
      while (startY < size.height) {
        canvas.drawLine(
          Offset(size.width / 2, startY),
          Offset(size.width / 2, (startY + dashLength).clamp(0, size.height)),
          paint,
        );
        startY += dashLength + gapLength;
      }
    } else {
      double startX = 0;
      while (startX < size.width) {
        canvas.drawLine(
          Offset(startX, size.height / 2),
          Offset((startX + dashLength).clamp(0, size.width), size.height / 2),
          paint,
        );
        startX += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScaleButton extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const _ScaleButton({required this.onTap, required this.child});

  @override
  State<_ScaleButton> createState() => _ScaleButtonState();
}

class _ScaleButtonState extends State<_ScaleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget? child;
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) => builder(context, child);
}
