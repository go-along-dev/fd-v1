import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showWebsiteSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Opening https://goalongweb.netlify.app',
          style: AppTextStyles.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.rMd)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showRateSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Opening app store rating page...',
          style: AppTextStyles.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.rMd)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 24),
                        _buildLogoSection(),
                        const SizedBox(height: 28),
                        _buildDescriptionCard(),
                        const SizedBox(height: 16),
                        _buildWebsiteTile(),
                        const SizedBox(height: 16),
                        _buildSocialSection(),
                        const SizedBox(height: 24),
                        _buildRateButton(),
                        const SizedBox(height: 16),
                        _buildFooter(),
                        const SizedBox(height: 32),
                      ],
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

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                boxShadow: AppTheme.shadowSm,
                border: Border.all(color: AppColors.borderLight, width: 1),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text('About', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/images/app_logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'GoAlong',
          style: AppTextStyles.h1.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            border: Border.all(color: AppColors.primaryMuted, width: 1),
          ),
          child: Text(
            'Version 1.0.0',
            style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryDark),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Built with \u2764\ufe0f by TeamDeco',
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppTheme.rSm),
                ),
                child: const Icon(Icons.info_outline_rounded,
                    size: 17, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text('About Go Along', style: AppTextStyles.h3),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Go Along is a community-driven carpooling platform designed to make everyday commutes smarter, greener, and more affordable. By connecting drivers with empty seats to passengers heading the same way, we help reduce traffic congestion and carbon emissions — one shared ride at a time.\n\n'
            'Whether you commute daily to work or need a one-off ride across the city, Go Along makes it easy to find trustworthy co-travellers who match your route and schedule. Every driver is verified, every ride is tracked, and your safety is always our top priority.',
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildWebsiteTile() {
    return GestureDetector(
      onTap: _showWebsiteSnackbar,
      child: Container(
        decoration: AppTheme.cardDecoration,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
              ),
              child: const Icon(Icons.language_rounded, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Website', style: AppTextStyles.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    'https://goalongweb.netlify.app',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialSection() {
    final socials = [
      _SocialItem(
        icon: Icons.facebook_rounded,
        label: 'Facebook',
        color: const Color(0xFF1877F2),
        bg: const Color(0xFFE7F0FD),
      ),
      _SocialItem(
        icon: Icons.tag_rounded,
        label: 'Twitter / X',
        color: const Color(0xFF1DA1F2),
        bg: const Color(0xFFE5F5FD),
      ),
      _SocialItem(
        icon: Icons.camera_alt_outlined,
        label: 'Instagram',
        color: const Color(0xFFE1306C),
        bg: const Color(0xFFFDE8EF),
      ),
      _SocialItem(
        icon: Icons.play_circle_outline_rounded,
        label: 'YouTube',
        color: const Color(0xFFFF0000),
        bg: const Color(0xFFFFEEEE),
      ),
    ];

    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Follow Us', style: AppTextStyles.h3),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: socials.map((s) => _buildSocialButton(s)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(_SocialItem social) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Opening ${social.label}...',
              style: AppTextStyles.body.copyWith(color: Colors.white),
            ),
            backgroundColor: social.color,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.rMd)),
            margin: const EdgeInsets.all(16),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: social.bg,
              borderRadius: BorderRadius.circular(AppTheme.rMd),
            ),
            child: Icon(social.icon, size: 24, color: social.color),
          ),
          const SizedBox(height: 6),
          Text(
            social.label.split(' ')[0],
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildRateButton() {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: _showRateSnackbar,
        child: Container(
          height: 56,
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
              const Icon(Icons.star_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text('Rate the App', style: AppTextStyles.buttonLarge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'Made with care in Bengaluru, India',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          '\u00a9 2025 Go Along Technologies Pvt. Ltd.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SocialItem {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;

  const _SocialItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
  });
}
