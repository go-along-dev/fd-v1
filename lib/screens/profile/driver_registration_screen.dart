import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/driver_provider.dart';
import '../../utils/error_handler.dart';

class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  static const int _totalSteps = 3;

  // Animation controllers
  late AnimationController _pageAnimController;
  late AnimationController _progressAnimController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _progressAnim;

  // Step 1: Personal Info
  final _fullNameController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  String? _profilePhotoPath;

  // Step 2: Vehicle Info
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _plateNumberController = TextEditingController();
  String _selectedVehicleType = 'Sedan';

  // Step 3: Documents
  bool _dlUploaded = false;
  bool _rcUploaded = false;
  bool _insuranceUploaded = false;

  // Review mode
  bool _isReviewMode = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _pageAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _progressAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnim = CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOutCubic,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOutCubic,
    ));

    _progressAnim = Tween<double>(
      begin: 0,
      end: 1 / _totalSteps,
    ).animate(CurvedAnimation(
      parent: _progressAnimController,
      curve: Curves.easeOutCubic,
    ));

    _pageAnimController.forward();
    _progressAnimController.forward();
  }

  void _animateToStep(int newStep, {bool reverse = false}) {
    _pageAnimController.reset();

    _slideAnim = Tween<Offset>(
      begin: Offset(reverse ? -0.15 : 0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOutCubic,
    ));

    final oldProgress = (_currentStep + 1) / _totalSteps;
    final newProgress = (newStep + 1) / _totalSteps;

    _progressAnim = Tween<double>(
      begin: oldProgress,
      end: newProgress,
    ).animate(CurvedAnimation(
      parent: _progressAnimController,
      curve: Curves.easeOutCubic,
    ));

    _progressAnimController.forward(from: 0);
    _pageAnimController.forward();
  }

  @override
  void dispose() {
    _pageAnimController.dispose();
    _progressAnimController.dispose();
    _fullNameController.dispose();
    _licenseNumberController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehicleColorController.dispose();
    _plateNumberController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _animateToStep(_currentStep + 1);
      setState(() => _currentStep++);
    } else {
      setState(() => _isReviewMode = true);
    }
  }

  void _previousStep() {
    if (_isReviewMode) {
      setState(() => _isReviewMode = false);
    } else if (_currentStep > 0) {
      _animateToStep(_currentStep - 1, reverse: true);
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void _editStep(int step) {
    _animateToStep(step);
    setState(() {
      _currentStep = step;
      _isReviewMode = false;
    });
  }

  Future<void> _handleUpload(String docType) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      if (!mounted) return;
      try {
        await context.read<DriverProvider>().uploadDocument(
          filePath: file.path,
          docType: docType,
        );
        if (!mounted) return;
        showSuccessSnackbar(context, 'Document uploaded!');
        if (docType == 'driving_license') {
          setState(() => _dlUploaded = true);
        } else if (docType == 'vehicle_rc') {
          setState(() => _rcUploaded = true);
        } else if (docType == 'vehicle_insurance') {
          setState(() => _insuranceUploaded = true);
        }
      } catch (e) {
        if (!mounted) return;
        showErrorSnackbar(context, e);
      }
    }
  }

  void _submitRegistration() async {
    try {
      await context.read<DriverProvider>().registerDriver(
        vehicleNumber: _plateNumberController.text,
        vehicleMake: _vehicleMakeController.text,
        vehicleModel: _vehicleModelController.text,
        vehicleType: _selectedVehicleType,
        vehicleColor: _vehicleColorController.text,
        licenseNumber: _licenseNumberController.text,
        seatCapacity: 4, // Using default
        mileageKmpl: 15.0, // Using default
      );
      if (!mounted) return;
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _SuccessDialog(
          onDone: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
      );
    } catch (e) {
      if (mounted) showErrorSnackbar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and progress
            _buildHeader(),
            // Content
            Expanded(
              child: _isReviewMode ? _buildReviewContent() : _buildStepContent(),
            ),
            // Bottom button
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Back button
              _ScaleButton(
                onTap: _previousStep,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.rSm),
                    boxShadow: AppTheme.shadowSm,
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isReviewMode
                          ? 'Review & Submit'
                          : 'Step ${_currentStep + 1} of $_totalSteps',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textTertiary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getStepTitle(),
                      style: AppTextStyles.h3,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Progress bar
          _buildProgressBar(),
          const SizedBox(height: 8),
          // Step indicators
          _buildStepIndicators(),
        ],
      ),
    );
  }

  String _getStepTitle() {
    if (_isReviewMode) return 'Review Your Details';
    switch (_currentStep) {
      case 0:
        return 'Personal Information';
      case 1:
        return 'Vehicle Details';
      case 2:
        return 'Document Upload';
      default:
        return '';
    }
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: _progressAnim,
      builder: (context, child) {
        final progress = _isReviewMode ? 1.0 : _progressAnim.value;
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildStepIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_totalSteps, (index) {
        final isCompleted = index < _currentStep || _isReviewMode;
        final isCurrent = index == _currentStep && !_isReviewMode;
        return Expanded(
          child: GestureDetector(
            onTap: isCompleted ? () => _editStep(index) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.primary
                          : isCurrent
                              ? AppColors.primarySurface
                              : AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted || isCurrent
                            ? AppColors.primary
                            : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: isCurrent
                                    ? AppColors.primary
                                    : AppColors.textTertiary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _getStepLabel(index),
                      style: AppTextStyles.caption.copyWith(
                        color: isCompleted || isCurrent
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                        fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  String _getStepLabel(int index) {
    switch (index) {
      case 0:
        return 'Personal';
      case 1:
        return 'Vehicle';
      case 2:
        return 'Documents';
      default:
        return '';
    }
  }

  Widget _buildStepContent() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _buildCurrentStepForm(),
        ),
      ),
    );
  }

  Widget _buildCurrentStepForm() {
    switch (_currentStep) {
      case 0:
        return _buildPersonalInfoStep();
      case 1:
        return _buildVehicleInfoStep();
      case 2:
        return _buildDocumentsStep();
      default:
        return const SizedBox();
    }
  }

  // Step 1: Personal Information
  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Photo upload
        Center(
          child: _buildPhotoUpload(),
        ),
        const SizedBox(height: 28),

        // Full Name
        _buildInputField(
          label: 'FULL NAME',
          hint: 'Enter your full name',
          controller: _fullNameController,
          prefixIcon: Icons.person_outline_rounded,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 20),

        // License Number
        _buildInputField(
          label: 'DRIVING LICENSE NUMBER',
          hint: 'e.g. DL-1234567890',
          controller: _licenseNumberController,
          prefixIcon: Icons.badge_outlined,
          textCapitalization: TextCapitalization.characters,
        ),
        const SizedBox(height: 20),

        // Info card
        _buildInfoCard(
          icon: Icons.info_outline_rounded,
          title: 'Why we need this?',
          description:
              'Your driving license number helps us verify your identity and ensures you are legally authorized to drive.',
        ),
      ],
    );
  }

  Widget _buildPhotoUpload() {
    return _ScaleButton(
      onTap: () {
        setState(() {
          _profilePhotoPath = _profilePhotoPath == null ? 'uploaded' : null;
        });
      },
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _profilePhotoPath != null
                  ? AppColors.primarySurface
                  : AppColors.surfaceVariant,
              border: Border.all(
                color: _profilePhotoPath != null
                    ? AppColors.primary
                    : AppColors.border,
                width: 3,
              ),
              boxShadow: _profilePhotoPath != null
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : AppTheme.shadowSm,
            ),
            child: _profilePhotoPath != null
                ? Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        size: 32,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add Photo',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            _profilePhotoPath != null ? 'Tap to change' : 'Upload your photo',
            style: AppTextStyles.bodySmall.copyWith(
              color: _profilePhotoPath != null
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Step 2: Vehicle Information
  Widget _buildVehicleInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Vehicle Type Selection
        _buildSectionLabel('VEHICLE TYPE'),
        const SizedBox(height: 10),
        _buildVehicleTypeSelector(),
        const SizedBox(height: 24),

        // Vehicle Make
        _buildInputField(
          label: 'VEHICLE MAKE',
          hint: 'e.g. Toyota, Honda, Ford',
          controller: _vehicleMakeController,
          prefixIcon: Icons.directions_car_outlined,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 20),

        // Vehicle Model
        _buildInputField(
          label: 'VEHICLE MODEL',
          hint: 'e.g. Camry, Civic, Mustang',
          controller: _vehicleModelController,
          prefixIcon: Icons.car_repair_outlined,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 20),

        // Vehicle Color
        _buildInputField(
          label: 'VEHICLE COLOR',
          hint: 'e.g. White, Black, Silver',
          controller: _vehicleColorController,
          prefixIcon: Icons.palette_outlined,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 20),

        // Plate Number
        _buildInputField(
          label: 'LICENSE PLATE NUMBER',
          hint: 'e.g. MH 01 AB 1234',
          controller: _plateNumberController,
          prefixIcon: Icons.pin_rounded,
          textCapitalization: TextCapitalization.characters,
        ),
      ],
    );
  }

  Widget _buildVehicleTypeSelector() {
    const types = [
      {'type': 'Sedan', 'icon': Icons.directions_car_rounded},
      {'type': 'SUV', 'icon': Icons.directions_car_filled_rounded},
      {'type': 'Hatchback', 'icon': Icons.electric_car_rounded},
    ];

    return Row(
      children: types.map((item) {
        final type = item['type'] as String;
        final icon = item['icon'] as IconData;
        final isSelected = _selectedVehicleType == type;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: type != types.last['type'] ? 10 : 0,
            ),
            child: _ScaleButton(
              onTap: () => setState(() => _selectedVehicleType = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primarySurface
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppTheme.rMd),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppTheme.rSm),
                      ),
                      child: Icon(
                        icon,
                        size: 24,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      type,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Step 3: Document Upload
  Widget _buildDocumentsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          icon: Icons.verified_user_outlined,
          title: 'Document Verification',
          description:
              'Please upload clear photos of your documents. All documents should be valid and clearly visible.',
        ),
        const SizedBox(height: 24),

        // Driving License Upload
        _buildDocumentUploadBox(
          label: 'Driving License',
          sublabel: 'Upload front and back photo',
          icon: Icons.badge_outlined,
          uploaded: _dlUploaded,
          onTap: () => _handleUpload('driving_license'),
        ),
        const SizedBox(height: 16),

        // RC Upload
        _buildDocumentUploadBox(
          label: 'Vehicle RC',
          sublabel: 'Registration certificate',
          icon: Icons.description_outlined,
          uploaded: _rcUploaded,
          onTap: () => _handleUpload('vehicle_rc'),
        ),
        const SizedBox(height: 16),

        // Insurance Upload
        _buildDocumentUploadBox(
          label: 'Vehicle Insurance',
          sublabel: 'Valid insurance document',
          icon: Icons.security_outlined,
          uploaded: _insuranceUploaded,
          onTap: () => _handleUpload('vehicle_insurance'),
        ),
        const SizedBox(height: 24),

        // Tips card
        _buildTipsCard(),
      ],
    );
  }

  Widget _buildDocumentUploadBox({
    required String label,
    required String sublabel,
    required IconData icon,
    required bool uploaded,
    required VoidCallback onTap,
  }) {
    return _ScaleButton(
      onTap: onTap,
      child: CustomPaint(
        painter: uploaded
            ? null
            : _DashedBorderPainter(
                color: AppColors.borderDark,
                borderRadius: AppTheme.rMd,
                strokeWidth: 1.5,
              ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: uploaded ? AppColors.primarySurface : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.rMd),
            border: uploaded
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
            boxShadow: uploaded
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: uploaded
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTheme.rSm),
                ),
                child: Icon(
                  uploaded ? Icons.check_circle_rounded : icon,
                  size: 26,
                  color: uploaded ? AppColors.primary : AppColors.textTertiary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uploaded ? '$label Uploaded' : label,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: uploaded
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      uploaded ? 'Tap to change' : sublabel,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: uploaded
                      ? AppColors.primary
                      : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  uploaded
                      ? Icons.check_rounded
                      : Icons.cloud_upload_outlined,
                  size: 18,
                  color: uploaded ? Colors.white : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.infoBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded,
                  size: 18, color: AppColors.info),
              const SizedBox(width: 8),
              Text(
                'Tips for better uploads',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTipItem('Ensure good lighting'),
          _buildTipItem('Keep the document flat'),
          _buildTipItem('All text should be readable'),
          _buildTipItem('Capture all four corners'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.info,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Review Content
  Widget _buildReviewContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReviewSection(
            title: 'Personal Information',
            step: 0,
            children: [
              _buildReviewItem('Full Name', _fullNameController.text.isEmpty
                  ? 'Not provided'
                  : _fullNameController.text),
              _buildReviewItem('License Number', _licenseNumberController.text.isEmpty
                  ? 'Not provided'
                  : _licenseNumberController.text),
              _buildReviewItem('Profile Photo', _profilePhotoPath != null
                  ? 'Uploaded'
                  : 'Not uploaded'),
            ],
          ),
          const SizedBox(height: 16),
          _buildReviewSection(
            title: 'Vehicle Details',
            step: 1,
            children: [
              _buildReviewItem('Vehicle Type', _selectedVehicleType),
              _buildReviewItem('Make', _vehicleMakeController.text.isEmpty
                  ? 'Not provided'
                  : _vehicleMakeController.text),
              _buildReviewItem('Model', _vehicleModelController.text.isEmpty
                  ? 'Not provided'
                  : _vehicleModelController.text),
              _buildReviewItem('Color', _vehicleColorController.text.isEmpty
                  ? 'Not provided'
                  : _vehicleColorController.text),
              _buildReviewItem('Plate Number', _plateNumberController.text.isEmpty
                  ? 'Not provided'
                  : _plateNumberController.text),
            ],
          ),
          const SizedBox(height: 16),
          _buildReviewSection(
            title: 'Documents',
            step: 2,
            children: [
              _buildReviewItem('Driving License', _dlUploaded
                  ? 'Uploaded'
                  : 'Not uploaded', isUploaded: _dlUploaded),
              _buildReviewItem('Vehicle RC', _rcUploaded
                  ? 'Uploaded'
                  : 'Not uploaded', isUploaded: _rcUploaded),
              _buildReviewItem('Vehicle Insurance', _insuranceUploaded
                  ? 'Uploaded'
                  : 'Not uploaded', isUploaded: _insuranceUploaded),
            ],
          ),
          const SizedBox(height: 24),
          _buildTermsCard(),
        ],
      ),
    );
  }

  Widget _buildReviewSection({
    required String title,
    required int step,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: AppTextStyles.h3),
                _ScaleButton(
                  onTap: () => _editStep(step),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value, {bool? isUploaded}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          Row(
            children: [
              if (isUploaded != null)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: isUploaded ? AppColors.success : AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                value,
                style: AppTextStyles.labelMedium.copyWith(
                  color: value == 'Not provided' || value == 'Not uploaded'
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTermsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'By submitting, you agree to our Terms of Service and Privacy Policy. Your information will be verified within 24-48 hours.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Common Widgets
  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? prefixIcon,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          textCapitalization: textCapitalization,
          keyboardType: keyboardType,
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 15,
              color: AppColors.textTertiary,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: AppColors.textTertiary)
                : null,
            filled: true,
            fillColor: Theme.of(context).inputDecorationTheme.fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.rMd),
              borderSide: BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.rMd),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.labelSmall.copyWith(
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.primaryMuted, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppTheme.rSm),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
        onTap: _isReviewMode ? _submitRegistration : _nextStep,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isReviewMode
                    ? 'Submit Registration'
                    : _currentStep == _totalSteps - 1
                        ? 'Review & Submit'
                        : 'Continue',
                style: AppTextStyles.buttonLarge,
              ),
              const SizedBox(width: 8),
              Icon(
                _isReviewMode
                    ? Icons.check_circle_rounded
                    : Icons.arrow_forward_rounded,
                size: 20,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Scale Button Widget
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
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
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

// Dashed Border Painter
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double borderRadius;
  final double strokeWidth;

  _DashedBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    const dashWidth = 8.0;
    const dashSpace = 5.0;

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

// Success Dialog
class _SuccessDialog extends StatefulWidget {
  final VoidCallback onDone;

  const _SuccessDialog({required this.onDone});

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppTheme.rXl),
              boxShadow: AppTheme.shadowXl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  'Registration Submitted!',
                  style: AppTextStyles.h2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  'Your driver registration has been submitted successfully. We will verify your documents within 24-48 hours.',
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // Done button
                _ScaleButton(
                  onTap: widget.onDone,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: Center(
                      child: Text('Done', style: AppTextStyles.buttonLarge),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
