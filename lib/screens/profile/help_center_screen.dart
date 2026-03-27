import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class _FaqItem {
  final String question;
  final String answer;
  bool expanded;

  _FaqItem({required this.question, required this.answer, this.expanded = false});
}

class _FaqCategory {
  final String title;
  final IconData icon;
  final Color color;
  final Color bg;
  final List<_FaqItem> items;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.color,
    required this.bg,
    required this.items,
  });
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final List<_FaqCategory> _categories = [
    _FaqCategory(
      title: 'Account',
      icon: Icons.person_outline_rounded,
      color: AppColors.primary,
      bg: AppColors.primarySurface,
      items: [
        _FaqItem(
          question: 'How do I update my profile information?',
          answer: 'Go to Profile > Edit Profile to update your name, email, or phone number. Changes are saved immediately after you tap "Save Changes".',
        ),
        _FaqItem(
          question: 'How do I change my password?',
          answer: 'You can change your password via Profile > Security Settings. You will receive an OTP on your registered phone number to verify the change.',
        ),
        _FaqItem(
          question: 'Can I have multiple accounts?',
          answer: 'No. Each phone number can only be associated with one Go Along account. Please use a single account for all your ride activity.',
        ),
        _FaqItem(
          question: 'How do I delete my account?',
          answer: 'Account deletion requests can be made through Profile > Settings > Delete Account. Please note this action is irreversible and all your data will be permanently removed.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Rides',
      icon: Icons.directions_car_outlined,
      color: AppColors.info,
      bg: AppColors.infoBg,
      items: [
        _FaqItem(
          question: 'How do I book a ride?',
          answer: 'Tap the "Find a Ride" button on the home screen, enter your destination, choose a time, and confirm. You will be matched with a driver going in the same direction.',
        ),
        _FaqItem(
          question: 'Can I cancel a booked ride?',
          answer: 'Yes, rides can be cancelled up to 30 minutes before the scheduled departure. Go to My Rides, select the booking, and tap "Cancel Ride". Repeated cancellations may affect your trust score.',
        ),
        _FaqItem(
          question: 'What if my driver doesn\'t show up?',
          answer: 'If your driver is more than 10 minutes late, you will receive an automatic notification. You can also contact them directly via in-app chat or call. A full refund is issued for no-shows.',
        ),
        _FaqItem(
          question: 'How are seats allocated in a shared ride?',
          answer: 'Seats are allocated on a first-come, first-served basis. Once all seats are filled the ride is marked as full. Drivers set the number of available seats when posting a ride.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Payments',
      icon: Icons.payment_outlined,
      color: AppColors.warning,
      bg: AppColors.warningBg,
      items: [
        _FaqItem(
          question: 'What payment methods are accepted?',
          answer: 'We accept UPI, debit cards, credit cards, and Go Along wallet credits. Cash payments can be enabled by drivers on a per-ride basis.',
        ),
        _FaqItem(
          question: 'How do I get a refund?',
          answer: 'Refunds for cancelled rides are processed automatically within 3–5 business days to your original payment method. For disputed charges, contact support within 48 hours.',
        ),
        _FaqItem(
          question: 'Is my payment information secure?',
          answer: 'Yes. All payment data is encrypted using industry-standard TLS. We do not store card details on our servers — payments are processed through certified PCI-DSS gateways.',
        ),
      ],
    ),
    _FaqCategory(
      title: 'Safety',
      icon: Icons.shield_outlined,
      color: AppColors.error,
      bg: AppColors.errorBg,
      items: [
        _FaqItem(
          question: 'How does Go Along verify drivers?',
          answer: 'All drivers undergo a background check, driving licence verification, and vehicle inspection before they can post rides. Their profiles display a verified badge upon approval.',
        ),
        _FaqItem(
          question: 'What is the SOS feature?',
          answer: 'During an active ride, tap the shield icon in the ride screen to access the SOS button. Pressing it will alert our safety team and share your live location with them immediately.',
        ),
        _FaqItem(
          question: 'Can I share my trip with someone?',
          answer: 'Yes. From the active ride screen tap "Share Trip" to send a live tracking link to any contact. They can view your route and estimated arrival in real time.',
        ),
        _FaqItem(
          question: 'How do I report unsafe behaviour?',
          answer: 'After a ride, you can rate and report your driver or co-passenger. For emergencies during a ride, use the in-app SOS. All reports are reviewed by our trust & safety team within 24 hours.',
        ),
      ],
    ),
  ];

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
                        _buildSearchHint(),
                        const SizedBox(height: 20),
                        ..._categories.map((cat) => _buildCategorySection(cat)),
                        const SizedBox(height: 12),
                        _buildContactButton(),
                        const SizedBox(height: 28),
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
          Text('Help Center', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildSearchHint() {
    return Container(
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 20, color: AppColors.textTertiary),
          const SizedBox(width: 10),
          Text('Search for help topics...', style: AppTextStyles.body),
        ],
      ),
    );
  }

  Widget _buildCategorySection(_FaqCategory category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: category.bg,
                  borderRadius: BorderRadius.circular(AppTheme.rSm),
                ),
                child: Icon(category.icon, size: 17, color: category.color),
              ),
              const SizedBox(width: 10),
              Text(category.title, style: AppTextStyles.h3),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: AppTheme.cardDecoration,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: category.items.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                final isLast = i == category.items.length - 1;
                return _buildFaqTile(item, isLast);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqTile(_FaqItem item, bool isLast) {
    return Column(
      children: [
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: item.expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: _buildTileHeader(item),
          secondChild: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTileHeader(item),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppTheme.rMd),
                  ),
                  child: Text(item.answer, style: AppTextStyles.body),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, thickness: 1, color: AppColors.borderLight),
      ],
    );
  }

  Widget _buildTileHeader(_FaqItem item) {
    return InkWell(
      onTap: () => setState(() => item.expanded = !item.expanded),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item.question,
                style: AppTextStyles.labelLarge,
              ),
            ),
            const SizedBox(width: 12),
            AnimatedRotation(
              turns: item.expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactButton() {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening support chat...', style: AppTextStyles.body.copyWith(color: Colors.white)),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rMd)),
              margin: const EdgeInsets.all(16),
            ),
          );
        },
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
              const Icon(Icons.headset_mic_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text('Contact Support', style: AppTextStyles.buttonLarge),
            ],
          ),
        ),
      ),
    );
  }
}
