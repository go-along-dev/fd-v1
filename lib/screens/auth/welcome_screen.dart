import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'auth_method_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bgController;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  double _slideValue = 0;
  bool _sliderTriggered = false;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_sliderTriggered) return;
    _sliderTriggered = true;
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const AuthMethodScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 280),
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
            _AnimatedSlantedBackground(controller: _bgController),
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(_fadeController),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        flex: 2,
                        child: SizedBox(),
                      ),
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // App logo — centered
                              Center(
                                child: Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        blurRadius: 32,
                                        offset: const Offset(0, 12),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, -2),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    'assets/images/welcome_logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'GoAlong',
                                style: AppTextStyles.displayLarge.copyWith(
                                  color: Colors.white,
                                  fontSize: 38,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Your daily commute, shared.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 24),
                              _SlideToStart(
                                value: _slideValue,
                                onChanged: (v) => setState(() => _slideValue = v),
                                onCompleted: _goNext,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'By continuing you agree to our Terms & Privacy',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _AnimatedSlantedBackground extends StatelessWidget {
  final AnimationController controller;

  const _AnimatedSlantedBackground({required this.controller});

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
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          final t = controller.value;
          return Stack(
            children: [
              _slantBand(
                top: -130 + (t * 30),
                left: -100,
                width: 380,
                color: AppColors.primary.withValues(alpha: 0.22),
              ),
              _slantBand(
                top: 80 - (t * 26),
                right: -120,
                width: 360,
                color: const Color(0xFF263238).withValues(alpha: 0.35),
              ),
              _slantBand(
                bottom: 100 + (t * 34),
                left: -80,
                width: 320,
                color: AppColors.primaryDark.withValues(alpha: 0.18),
              ),
              _slantBand(
                bottom: -120 + (t * 28),
                right: -140,
                width: 420,
                color: const Color(0xFF111A1E).withValues(alpha: 0.55),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _slantBand({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double width,
    required Color color,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: -0.36,
        child: Container(
          width: width,
          height: 180,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(36),
          ),
        ),
      ),
    );
  }
}

class _SlideToStart extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback onCompleted;

  const _SlideToStart({
    required this.value,
    required this.onChanged,
    required this.onCompleted,
  });

  @override
  State<_SlideToStart> createState() => _SlideToStartState();
}

class _SlideToStartState extends State<_SlideToStart> {
  double _dragValue = 0;
  bool _dragging = false;
  bool _triggered = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const knobSize = 70.0;
        final maxX = width - knobSize - 8;
        final effectiveValue = _dragging ? _dragValue : widget.value;
        final knobX = 4 + (maxX * effectiveValue);

        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: Text(
                    'GET STARTED',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: knobX,
                top: 5,
                child: GestureDetector(
                  onHorizontalDragStart: (_) {
                    if (!_triggered) {
                      setState(() {
                        _dragging = true;
                        _dragValue = widget.value;
                      });
                    }
                  },
                  onHorizontalDragUpdate: (details) {
                    if (!_triggered) {
                      final next = (_dragValue + details.delta.dx / maxX).clamp(0.0, 1.0);
                      setState(() => _dragValue = next);
                      if (next >= 0.96) {
                        setState(() => _triggered = true);
                        HapticFeedback.mediumImpact();
                        widget.onChanged(1.0);
                        widget.onCompleted();
                      }
                    }
                  },
                  onHorizontalDragEnd: (_) {
                    if (!_triggered) {
                      setState(() {
                        _dragging = false;
                        _dragValue = 0;
                      });
                      widget.onChanged(0);
                    }
                  },
                  child: Container(
                    width: knobSize,
                    height: knobSize,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
