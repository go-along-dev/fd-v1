import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen>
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _buildBadge(),
                        const SizedBox(height: 20),
                        ..._sections.map(_buildSection),
                        const SizedBox(height: 24),
                        _buildWebsiteNote(),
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
          Text('Privacy Policy', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.primaryMuted, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Your privacy matters to us — Last updated: March 2025',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(_PrivacySection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Container(
        decoration: AppTheme.cardDecoration,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppTheme.rSm),
                  ),
                  child: Icon(section.icon, size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(section.title, style: AppTextStyles.h3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(section.content, style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsiteNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.link_rounded, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                text: 'Full policy available at ',
                style: AppTextStyles.bodySmall,
                children: [
                  TextSpan(
                    text: 'https://goalongweb.netlify.app',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const List<_PrivacySection> _sections = [
    _PrivacySection(
      icon: Icons.person_outline_rounded,
      title: 'Information We Collect',
      content:
          'When you create a Go Along account, we collect personal information such as your name, phone number, email address, and profile photo. For drivers, we also collect government-issued ID details and vehicle registration information for verification purposes. During ride activity, we collect precise location data, device identifiers, and usage logs to facilitate matching and ensure safety.',
    ),
    _PrivacySection(
      icon: Icons.data_usage_rounded,
      title: 'How We Use Your Information',
      content:
          'We use the information we collect to operate, maintain, and improve the Go Along platform; to match passengers with drivers; to process payments; to communicate with you about your rides and account; to personalise your in-app experience; and to comply with legal obligations. We may also use anonymised, aggregated data for analytics and product development. We do not sell your personal data to third parties.',
    ),
    _PrivacySection(
      icon: Icons.location_on_outlined,
      title: 'Location Data',
      content:
          'Precise location is accessed only while the App is in use or when a ride is active in the background. Location data is used solely to display your position on the map, enable ride matching, and share your live location with co-passengers for safety. You can revoke location permissions at any time through your device settings, though this will limit certain App features. We do not track your location when the App is closed.',
    ),
    _PrivacySection(
      icon: Icons.share_outlined,
      title: 'Data Sharing',
      content:
          'We share information with other users (drivers and passengers) as necessary to facilitate a ride, including your name, rating, and pickup location. We engage third-party service providers for payment processing, cloud infrastructure, analytics, and customer support. These providers are contractually bound to handle your data securely and only as directed by us. We may disclose information to law enforcement or regulatory bodies when required by law.',
    ),
    _PrivacySection(
      icon: Icons.lock_outline_rounded,
      title: 'Data Security',
      content:
          'We implement industry-standard security measures including TLS encryption for data in transit, AES-256 encryption for data at rest, and strict access controls within our infrastructure. Payment card details are never stored on our servers. While we strive to protect your personal information, no system is completely immune to security threats. We encourage you to use a strong, unique password and to log out of the App when using shared devices.',
    ),
    _PrivacySection(
      icon: Icons.tune_rounded,
      title: 'Your Rights & Choices',
      content:
          'You have the right to access, correct, or delete the personal data we hold about you. You may export your data or withdraw consent for certain data processing activities at any time. To exercise these rights, visit Profile > Settings > Data & Privacy within the App, or contact our support team. We will respond to verified requests within 30 days. Deleting your account will result in the permanent removal of all personal data, subject to legally mandated retention periods.',
    ),
  ];
}

class _PrivacySection {
  final IconData icon;
  final String title;
  final String content;

  const _PrivacySection({
    required this.icon,
    required this.title,
    required this.content,
  });
}
