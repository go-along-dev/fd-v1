import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// GoAlong brand logo widget — matches the provided logo:
/// Blue-to-green "G" globe with road stripe and paper plane
class GoAlongLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool lightText;

  const GoAlongLogo({
    super.key,
    this.size = 72,
    this.showText = true,
    this.lightText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoMark(size: size),
        if (showText) ...[
          const SizedBox(height: 10),
          _LogoText(size: size * 0.32, light: lightText),
        ],
      ],
    );
  }
}

class _LogoMark extends StatelessWidget {
  final double size;
  const _LogoMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFF2196F3), Color(0xFF00897B)],
          center: Alignment.topLeft,
          radius: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BFA6).withValues(alpha: 0.3),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Globe icon base
          Icon(
            Icons.language_rounded,
            size: size * 0.55,
            color: Colors.white.withValues(alpha: 0.85),
          ),
          // Road stripe overlay
          Positioned(
            bottom: size * 0.08,
            child: Container(
              width: size * 0.65,
              height: size * 0.16,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF76FF03).withValues(alpha: 0.0),
                    const Color(0xFF76FF03),
                    const Color(0xFF76FF03).withValues(alpha: 0.0),
                  ],
                ),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          // Paper plane / arrow
          Positioned(
            top: size * 0.1,
            right: size * 0.08,
            child: Transform.rotate(
              angle: -0.6,
              child: Icon(
                Icons.send_rounded,
                size: size * 0.26,
                color: const Color(0xFFCCFF90),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoText extends StatelessWidget {
  final double size;
  final bool light;
  const _LogoText({required this.size, required this.light});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Go',
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF00BFA6),
              letterSpacing: -0.5,
            ),
          ),
          TextSpan(
            text: 'Along',
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w800,
              color: light ? Colors.white : const Color(0xFF1A2E35),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact version — just the "G" badge
class GoAlongBadge extends StatelessWidget {
  final double size;
  const GoAlongBadge({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF26C6DA), Color(0xFF00897B)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'G',
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Positioned(
            bottom: size * 0.1,
            right: size * 0.08,
            child: Icon(
              Icons.send_rounded,
              size: size * 0.2,
              color: const Color(0xFFCCFF90),
            ),
          ),
        ],
      ),
    );
  }
}
