import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'email_signup_screen.dart';
import 'role_select_screen.dart';

class AuthMethodScreen extends StatefulWidget {
  const AuthMethodScreen({super.key});

  @override
  State<AuthMethodScreen> createState() => _AuthMethodScreenState();
}

class _AuthMethodScreenState extends State<AuthMethodScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  bool _googleLoading = false;
  bool _appleLoading = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onGoogle() async {
    HapticFeedback.lightImpact();
    setState(() => _googleLoading = true);
    // Simulate OAuth loading
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _googleLoading = false);
    _pushToRoleSelect();
  }

  Future<void> _onApple() async {
    HapticFeedback.lightImpact();
    setState(() => _appleLoading = true);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _appleLoading = false);
    _pushToRoleSelect();
  }

  void _onEmail() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const EmailSignUpScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Shared content row — identical structure for every auth button.
  /// Icon is always in a 26×26 box so PNG and Material glyphs occupy
  /// the same space. Gap and text style are the same for all three.
  Widget _row({
    required Widget icon,
    required String label,
    required Color textColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: Center(child: icon),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: AppTextStyles.buttonLarge.copyWith(
            color: textColor,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  void _pushToRoleSelect() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const RoleSelectScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            const _DarkBackground(),
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const Spacer(flex: 2),

                        // Logo + name
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 30,
                                offset: const Offset(0, 12),
                              ),
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 24,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/welcome_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'GoAlong',
                          style: AppTextStyles.displayLarge.copyWith(
                            color: Colors.white,
                            fontSize: 32,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Create an account or sign in',
                          style: AppTextStyles.body.copyWith(
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const Spacer(flex: 3),

                        // Google button
                        _AuthButton(
                          onTap: _googleLoading || _appleLoading ? null : _onGoogle,
                          isLoading: _googleLoading,
                          loadingColor: const Color(0xFFDB4437),
                          backgroundColor: Colors.white.withValues(alpha: 0.96),
                          child: _row(
                            icon: Image.asset(
                              'assets/images/google_icon.png',
                              width: 20,
                              height: 20,
                              fit: BoxFit.contain,
                            ),
                            label: 'Continue with Google',
                            textColor: const Color(0xFF1C1C1E),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Apple button
                        _AuthButton(
                          onTap: _googleLoading || _appleLoading ? null : _onApple,
                          isLoading: _appleLoading,
                          loadingColor: Colors.white,
                          backgroundColor: const Color(0xFF1A1A1A),
                          hasBorder: true,
                          child: _row(
                            icon: const Icon(
                              Icons.apple_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            label: 'Continue with Apple',
                            textColor: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Divider
                        Row(
                          children: [
                            Expanded(child: Container(height: 1, color: Colors.white.withValues(alpha: 0.15))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'or',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                            ),
                            Expanded(child: Container(height: 1, color: Colors.white.withValues(alpha: 0.15))),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Email button
                        _AuthButton(
                          onTap: _googleLoading || _appleLoading ? null : _onEmail,
                          isLoading: false,
                          loadingColor: Colors.white,
                          useGradient: true,
                          child: _row(
                            icon: const Icon(
                              Icons.mail_outline_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            label: 'Continue with Email',
                            textColor: Colors.white,
                          ),
                        ),

                        const Spacer(flex: 2),

                        Text(
                          'By continuing you agree to our Terms & Privacy',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.38),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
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
}

// ─── Auth button ────────────────────────────────────────────────────────────
class _AuthButton extends StatefulWidget {
  final VoidCallback? onTap;
  final bool isLoading;
  final Color loadingColor;
  final bool useGradient;
  final Color? backgroundColor;
  final bool hasBorder;
  final Widget child;

  const _AuthButton({
    required this.onTap,
    required this.isLoading,
    required this.loadingColor,
    required this.child,
    this.useGradient = false,
    this.backgroundColor,
    this.hasBorder = false,
  });

  @override
  State<_AuthButton> createState() => _AuthButtonState();
}

class _AuthButtonState extends State<_AuthButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: widget.useGradient ? AppColors.primaryGradient : null,
            color: widget.useGradient ? null : widget.backgroundColor,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            border: widget.hasBorder
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 1.5,
                  )
                : null,
            boxShadow: [
              if (widget.useGradient)
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.38),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor:
                          AlwaysStoppedAnimation(widget.loadingColor),
                    ),
                  )
                : widget.child,
          ),
        ),
      ),
    );
  }
}

// ─── Static dark background (no animation needed here) ────────────────────
class _DarkBackground extends StatelessWidget {
  const _DarkBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF071217), Color(0xFF0D1B21), Color(0xFF1A2E35)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            left: -80,
            child: Transform.rotate(
              angle: -0.36,
              child: Container(
                width: 380,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            right: -100,
            child: Transform.rotate(
              angle: -0.36,
              child: Container(
                width: 320,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
