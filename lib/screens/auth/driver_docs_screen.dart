import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/role_provider.dart';
import '../../providers/driver_provider.dart';
import '../../utils/error_handler.dart';

class DriverDocsScreen extends StatefulWidget {
  const DriverDocsScreen({super.key});

  @override
  State<DriverDocsScreen> createState() => _DriverDocsScreenState();
}

class _DriverDocsScreenState extends State<DriverDocsScreen>
    with SingleTickerProviderStateMixin {
  final _licensePlateController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _vehicleColorController = TextEditingController();

  String _selectedVehicleType = 'Sedan';
  bool _dlUploaded = false;
  bool _rcUploaded = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AppColors.updateBrightness(Theme.of(context).brightness);
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _licensePlateController.dispose();
    _licenseNumberController.dispose();
    _vehicleColorController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextCapitalization capitalization = TextCapitalization.none,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          textCapitalization: capitalization,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
          ),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: AppColors.textTertiary)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleTypeChips() {
    const types = ['Sedan', 'SUV', 'Hatchback'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VEHICLE TYPE',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: types.map((type) {
            final isSelected = _selectedVehicleType == type;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedVehicleType = type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                    right: type != types.last ? 10 : 0,
                  ),
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primarySurface
                        : AppColors.surfaceVariant,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    type,
                    style: AppTextStyles.chipLabel.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUploadArea({
    required String label,
    required String sublabel,
    required bool uploaded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: uploaded ? AppColors.primarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rMd),
          border: Border.all(
            color: uploaded ? AppColors.primary : AppColors.borderDark,
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: uploaded
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppTheme.rSm),
              ),
              child: Icon(
                uploaded
                    ? Icons.check_circle_rounded
                    : Icons.cloud_upload_outlined,
                size: 22,
                color: uploaded ? AppColors.primary : AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    uploaded ? 'Uploaded' : label,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: uploaded
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
              size: 22,
            ),
          ],
        ),
      ),
    );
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
        }
      } catch (e) {
        if (!mounted) return;
        showErrorSnackbar(context, e);
      }
    }
  }

  void _onSubmit() async {
    try {
      await context.read<DriverProvider>().registerDriver(
            vehicleNumber: _licensePlateController.text,
            vehicleMake: '', // Not in UI
            vehicleModel: 'Generic', 
            vehicleType: _selectedVehicleType,
            vehicleColor: _vehicleColorController.text,
            licenseNumber: _licenseNumberController.text,
            seatCapacity: 4,
            mileageKmpl: 15.0,
          );
      if (!mounted) return;
      final roleProvider = Provider.of<RoleProvider>(context, listen: false);
      roleProvider.setDriverOnboardingComplete();
      roleProvider.setRole('driver');
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      showErrorSnackbar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    const totalSteps = 3;
    const currentStep = 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back button
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.rSm),
                              boxShadow: AppTheme.shadowSm,
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              size: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Progress dots
                        Row(
                          children: List.generate(totalSteps, (i) {
                            final isActive = i < currentStep;
                            final isCurrent = i == currentStep - 1;
                            return Container(
                              margin: EdgeInsets.only(
                                right: i < totalSteps - 1 ? 8 : 0,
                              ),
                              width: isCurrent ? 28 : 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.primary
                                    : AppColors.border,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.rFull),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 28),

                        // Title
                        Text(
                          'Driver Details',
                          style: AppTextStyles.h1,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Vehicle info and documents',
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: 28),

                        // License Plate
                        _buildField(
                          label: 'LICENSE PLATE',
                          controller: _licensePlateController,
                          hint: 'MH 01 AB 1234',
                          capitalization: TextCapitalization.characters,
                          prefixIcon: Icons.pin_rounded,
                        ),
                        const SizedBox(height: 20),

                        // License Number
                        _buildField(
                          label: 'LICENSE NUMBER',
                          controller: _licenseNumberController,
                          hint: 'DL-1234567890',
                          capitalization: TextCapitalization.characters,
                          prefixIcon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 20),

                        // Vehicle Type Chips
                        _buildVehicleTypeChips(),
                        const SizedBox(height: 20),

                        // Vehicle Color
                        _buildField(
                          label: 'VEHICLE COLOR',
                          controller: _vehicleColorController,
                          hint: 'e.g. White, Black, Silver',
                          prefixIcon: Icons.palette_outlined,
                        ),
                        const SizedBox(height: 28),

                        // Upload sections
                        Text(
                          'DOCUMENTS',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 10),

                        _buildUploadArea(
                          label: 'Driving License',
                          sublabel: 'Upload front and back photo',
                          uploaded: _dlUploaded,
                          onTap: () => _handleUpload('driving_license'),
                        ),
                        const SizedBox(height: 12),

                        _buildUploadArea(
                          label: 'Vehicle RC',
                          sublabel: 'Registration certificate',
                          uploaded: _rcUploaded,
                          onTap: () => _handleUpload('vehicle_rc'),
                        ),
                      ],
                    ),
                  ),
                ),

                // Submit button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _onSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.rFull),
                        ),
                      ),
                      child: Text(
                        'Submit & Start Driving',
                        style: AppTextStyles.buttonLarge,
                      ),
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
