import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class TermsScreen extends StatefulWidget {
  /// If [showAsModal] is true an "Accept & Continue" button appears at the bottom.
  final bool showAsModal;

  const TermsScreen({super.key, this.showAsModal = false});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final ScrollController _scrollController = ScrollController();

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
    _scrollController.dispose();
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
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        _buildLastUpdated(),
                        const SizedBox(height: 20),
                        ..._sections.map(_buildSection),
                        const SizedBox(height: 24),
                        _buildWebsiteNote(),
                        SizedBox(height: widget.showAsModal ? 100 : 32),
                      ],
                    ),
                  ),
                ),
                if (widget.showAsModal) _buildAcceptButton(context),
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
          Text('Terms of Service', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildLastUpdated() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
        border: Border.all(color: AppColors.primaryMuted, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            'Last updated: March 2025',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryDark),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(_TermsSection section) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.rXs),
                  ),
                  child: Text(
                    section.number,
                    style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(section.title, style: AppTextStyles.h3),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                text: 'Full terms available at ',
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

  Widget _buildAcceptButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppTheme.shadowMd,
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(true),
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
            child: Center(child: Text('Accept & Continue', style: AppTextStyles.buttonLarge)),
          ),
        ),
      ),
    );
  }

  static const List<_TermsSection> _sections = [
    _TermsSection(
      number: '01',
      title: 'Acceptance of Terms',
      content:
          'By accessing or using the Go Along mobile application ("App"), you agree to be bound by these Terms of Service ("Terms"). If you do not agree to these Terms in full, you must not use the App. These Terms constitute a binding legal agreement between you and Go Along Technologies Pvt. Ltd. ("Company", "we", "us", or "our"). Your continued use of the App after any amendments to the Terms shall constitute your acceptance of those changes.',
    ),
    _TermsSection(
      number: '02',
      title: 'Use of the Service',
      content:
          'Go Along provides a platform that connects passengers seeking rides with drivers travelling along similar routes. You agree to use the App solely for lawful purposes and in a manner consistent with all applicable laws and regulations. You may not use the App to engage in any fraudulent, harmful, or abusive activity. We reserve the right to suspend or terminate your access if you are found to be in violation of these Terms or applicable law.',
    ),
    _TermsSection(
      number: '03',
      title: 'User Accounts & Eligibility',
      content:
          'To use the App you must be at least 18 years of age and legally capable of entering into binding contracts. You are responsible for maintaining the confidentiality of your account credentials and for all activity that occurs under your account. You agree to provide accurate and current information during registration. Go Along reserves the right to verify your identity and vehicle information at any time and to suspend accounts that fail verification.',
    ),
    _TermsSection(
      number: '04',
      title: 'Payments & Refunds',
      content:
          'Ride contributions are facilitated through the App using third-party payment processors. Go Along is not a transportation service provider and does not charge commercial fares; contributions are intended solely to cover shared fuel and toll costs. Refunds for cancelled rides are processed within 3-5 business days. Disputed charges must be raised within 48 hours of the transaction. Go Along is not liable for payment processing errors caused by third-party gateways.',
    ),
    _TermsSection(
      number: '05',
      title: 'Limitation of Liability',
      content:
          'To the maximum extent permitted by applicable law, Go Along and its affiliates, officers, employees, and partners shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of or inability to use the App or the rides arranged through it. Our total aggregate liability for any claim arising out of or relating to these Terms shall not exceed the amount paid by you to Go Along in the twelve (12) months preceding the claim.',
    ),
    _TermsSection(
      number: '06',
      title: 'Governing Law & Dispute Resolution',
      content:
          'These Terms shall be governed by and construed in accordance with the laws of India, without regard to its conflict of law provisions. Any disputes arising under these Terms shall first be attempted to be resolved through good-faith negotiation. If unresolved within 30 days, disputes shall be subject to binding arbitration in Bengaluru, Karnataka, under the Arbitration and Conciliation Act, 1996. Nothing herein prevents either party from seeking injunctive relief in a court of competent jurisdiction.',
    ),
  ];
}

class _TermsSection {
  final String number;
  final String title;
  final String content;

  const _TermsSection({
    required this.number,
    required this.title,
    required this.content,
  });
}
