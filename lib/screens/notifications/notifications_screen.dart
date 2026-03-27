import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      icon: Icons.check_circle_rounded,
      iconColor: AppColors.success,
      title: 'Ride Confirmed',
      message: 'Your ride with Rahul K. is confirmed for tomorrow at 9:00 AM.',
      time: '2 min ago',
      isRead: false,
    ),
    _NotificationItem(
      icon: Icons.directions_car_rounded,
      iconColor: AppColors.primary,
      title: 'Driver is on the way',
      message: 'Sneha M. is 5 minutes away from your pickup location.',
      time: '15 min ago',
      isRead: false,
    ),
    _NotificationItem(
      icon: Icons.payment_rounded,
      iconColor: AppColors.warning,
      title: 'Payment Received',
      message: 'You received ₹150 for your ride to BKC.',
      time: '1 hr ago',
      isRead: true,
    ),
    _NotificationItem(
      icon: Icons.star_rounded,
      iconColor: AppColors.star,
      title: 'New Rating',
      message: 'You received a 5-star rating from Amit P.',
      time: '3 hr ago',
      isRead: true,
    ),
    _NotificationItem(
      icon: Icons.campaign_rounded,
      iconColor: AppColors.info,
      title: 'Weekend Offer',
      message: 'Get 20% cashback on all rides this weekend!',
      time: '1 day ago',
      isRead: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppTheme.rMd),
                          border: Border.all(color: AppColors.border),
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
                    Expanded(child: Text('Notifications', style: AppTextStyles.h1)),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() {
                          for (var n in _notifications) {
                            n.isRead = true;
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(AppTheme.rFull),
                        ),
                        child: Text(
                          'Mark all read',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 300 + (index * 80)),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: _buildNotificationCard(_notifications[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(_NotificationItem notification) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => notification.isRead = true);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.isRead ? AppColors.surface : AppColors.primarySurface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: Border.all(
            color: notification.isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.2),
            width: notification.isRead ? 1 : 1.5,
          ),
          boxShadow: AppTheme.shadowMd,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: notification.iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.rMd),
              ),
              child: Icon(notification.icon, size: 24, color: notification.iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(notification.message, style: AppTextStyles.body.copyWith(color: AppColors.textSecondary, height: 1.4)),
                  const SizedBox(height: 8),
                  Text(notification.time, style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String time;
  bool isRead;

  _NotificationItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
  });
}
