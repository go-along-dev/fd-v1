import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import 'role_select_screen.dart';
import '../home/home_screen.dart';
import '../../utils/error_handler.dart';
import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../models/user.dart';
import 'dart:developer' as dev;

class OtpScreen extends StatefulWidget {
  /// When true this OTP verifies the email (step 1). When false it verifies
  /// the phone number (step 2 / the original phone-OTP step).
  final bool isEmailVerification;

  /// The contact string shown in the subtitle ("sent a code to …").
  final String contactInfo;

  const OtpScreen({
    super.key,
    this.isEmailVerification = false,
    this.contactInfo = '+91 98765 43210',
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  int _resendSeconds = 42;
  Timer? _resendTimer;
  bool _isVerifying = false;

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

    // Start resend timer
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _resendTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Widget _buildOtpBox(int index) {
    final hasValue = _controllers[index].text.isNotEmpty;

    return SizedBox(
      width: 48,
      height: 60,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.statNumber.copyWith(
          color: hasValue ? AppColors.primary : AppColors.textPrimary,
        ),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: hasValue 
              ? AppColors.primarySurface 
              : Theme.of(context).inputDecorationTheme.fillColor,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.rMd),
            borderSide: BorderSide(
              color: hasValue ? AppColors.primary : AppColors.border,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.rMd),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
        onChanged: (value) {
          setState(() {});
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          }
          if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }

          // Auto-verify when all fields filled
          final allFilled =
              _controllers.every((c) => c.text.isNotEmpty);
          if (allFilled) {
            _autoVerify();
          }
        },
      ),
    );
  }

  void _autoVerify() {
    if (_isVerifying) return;
    setState(() => _isVerifying = true);

    // Mock auto-verify after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      _onVerify();
    });
  }

  void _onVerify() async {
    // ── Email verification step ──────────────────────────────────────────
    // After verifying the email OTP the user picks their role then fills in
    // personal details. We do NOT log them in yet.
    if (widget.isEmailVerification) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const RoleSelectScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 350),
        ),
      );
      return;
    }

    // ── Phone verification step (original flow) ──────────────────────────
    setState(() => _isVerifying = true);

    try {
      final otpCode = _controllers.map((c) => c.text).join();
      await context.read<AuthProvider>().verifyOtp(otpCode);

      if (!mounted) return;
      if (context.read<AuthProvider>().isLoggedIn) {
        // --- SENIOR ENGINEER INTEGRATION START ---
        // After Supabase login succeeds, we SYNC with FastAPI
        dev.log('🎯 OTP VERIFIED - PROCEEDING TO BACKEND SYNC');
        
        try {
          final auth = context.read<AuthProvider>();
          
          // Using the new ApiService for production sync
          final syncedUser = await ApiService.instance.syncUser(
            name: auth.currentUser?.name ?? 'User',
            phone: auth.currentUser?.phone ?? '',
            role: auth.currentUser?.role ?? 'passenger',
          );
          
          dev.log('🚀 BACKEND SYNC SUCCESS: ${syncedUser.name}');
          
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } catch (syncError) {
          dev.log('❌ BACKEND SYNC FAILED: $syncError');
          // Still go home, but with a warning (fallback handled by AuthProvider)
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        }
        // --- END INTEGRATION ---
      }
    } catch (e) {
      if (e is DioException) {
        showErrorSnackbar(context, e.message ?? 'Verification failed');
      } else {
        showErrorSnackbar(context, 'Verification failed. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userRole = context.read<AuthProvider>().userRole;
    // Email OTP is always step 1 of 3 in the new flow
    final totalSteps = widget.isEmailVerification ? 3 : (userRole == 'driver' ? 3 : 2);
    final currentStep = widget.isEmailVerification ? 1 : 2;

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

                        // Progress dots — only shown for the phone-OTP step
                        if (!widget.isEmailVerification) ...[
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
                          const SizedBox(height: 36),
                        ] else
                          const SizedBox(height: 8),

                        // Icon
                        Center(
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.rLg),
                            ),
                            child: Icon(
                              widget.isEmailVerification
                                  ? Icons.mark_email_read_outlined
                                  : Icons.phone_android_rounded,
                              size: 34,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Title
                        Center(
                          child: Text(
                            'Enter verification code',
                            style: AppTextStyles.h2,
                          ),
                        ),
                        const SizedBox(height: 10),

                        Center(
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: AppTextStyles.body,
                              children: [
                                TextSpan(
                                  text: widget.isEmailVerification
                                      ? 'We sent a 6-digit code to '
                                      : 'We sent a 6-digit code to ',
                                ),
                                TextSpan(
                                  text: context.watch<AuthProvider>().pendingPhone ?? widget.contactInfo,
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),

                        // OTP boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (i) {
                            return Padding(
                              padding:
                                  EdgeInsets.only(left: i == 0 ? 0 : 12),
                              child: _buildOtpBox(i),
                            );
                          }),
                        ),
                        const SizedBox(height: 28),

                        // Resend text
                        Center(
                          child: _resendSeconds > 0
                              ? Text(
                                  'Resend code in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                )
                              : GestureDetector(
                                  onTap: _isVerifying
                                      ? null
                                      : () async {
                                    setState(() => _resendSeconds = 42);
                                    _resendTimer?.cancel();
                                    _resendTimer = Timer.periodic(
                                      const Duration(seconds: 1),
                                      (timer) {
                                        if (_resendSeconds > 0) {
                                          setState(
                                              () => _resendSeconds--);
                                        } else {
                                          timer.cancel();
                                        }
                                      },
                                    );
                                    try {
                                      await context
                                          .read<AuthProvider>()
                                          .resendOtp();
                                      if (!context.mounted) return;
                                      showSuccessSnackbar(
                                        context,
                                        'OTP resent!',
                                      );
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      showErrorSnackbar(context, e.toString());
                                    }
                                  },
                                  child: Text(
                                    'Resend Code',
                                    style:
                                        AppTextStyles.labelLarge.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                        ),

                        if (_isVerifying) ...[
                          const SizedBox(height: 32),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                        AppColors.primary),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Verifying...',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Verify button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isVerifying ? null : _onVerify,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.5),
                        disabledForegroundColor:
                            Colors.white.withValues(alpha: 0.7),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.rFull),
                        ),
                      ),
                      child: Text(
                        'Verify',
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
