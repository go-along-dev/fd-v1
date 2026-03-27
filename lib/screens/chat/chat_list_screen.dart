import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final List<_ChatConversation> _conversations = [
    _ChatConversation(
      id: '1',
      name: 'Rajesh Kumar',
      lastMessage: 'On my way! Will reach in 5 mins',
      time: '2 min ago',
      unreadCount: 2,
      isOnline: true,
      avatarColor: AppColors.primary,
    ),
    _ChatConversation(
      id: '2',
      name: 'Andheri to Bandra Pool',
      lastMessage: 'Great, I\'ll ping when 5 mins away.',
      time: '8:14 AM',
      unreadCount: 0,
      isOnline: true,
      isGroupChat: true,
      memberCount: 4,
      avatarColor: AppColors.teal,
    ),
    _ChatConversation(
      id: '3',
      name: 'Priya Sharma',
      lastMessage: 'Thanks for the ride! See you tomorrow.',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: false,
      avatarColor: AppColors.warning,
    ),
    _ChatConversation(
      id: '4',
      name: 'Mumbai-Pune Express',
      lastMessage: 'Anyone joining the 6 AM ride?',
      time: 'Yesterday',
      unreadCount: 5,
      isOnline: true,
      isGroupChat: true,
      memberCount: 8,
      avatarColor: AppColors.info,
    ),
    _ChatConversation(
      id: '5',
      name: 'Amit Patel',
      lastMessage: 'Perfect timing, thanks!',
      time: 'Mon',
      unreadCount: 0,
      isOnline: false,
      avatarColor: AppColors.primaryDark,
    ),
    _ChatConversation(
      id: '6',
      name: 'Office Commute Group',
      lastMessage: 'Rohit: I\'ll be at the pickup point by 8:30',
      time: 'Mon',
      unreadCount: 0,
      isOnline: true,
      isGroupChat: true,
      memberCount: 6,
      avatarColor: AppColors.success,
    ),
    _ChatConversation(
      id: '7',
      name: 'Sneha Reddy',
      lastMessage: 'Can you drop me at the metro station?',
      time: 'Sun',
      unreadCount: 0,
      isOnline: false,
      avatarColor: AppColors.error,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _navigateToChat(_ChatConversation conversation) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ChatScreen(bookingId: conversation.id),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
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
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(AppTheme.rMd),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text('Messages', style: AppTextStyles.h2),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          // Search functionality
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(AppTheme.rMd),
                          ),
                          child: Icon(
                            Icons.search,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                    ),
                    child: TextField(
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search conversations...',
                        hintStyle: AppTextStyles.body.copyWith(
                          color: AppColors.textTertiary,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textTertiary,
                          size: 20,
                        ),
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Chat list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: _conversations.length,
                    itemBuilder: (context, index) {
                      final conversation = _conversations[index];
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 400 + (index * 60)),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(20 * (1 - value), 0),
                              child: child,
                            ),
                          );
                        },
                        child: _buildConversationTile(conversation),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // Floating action button for new chat
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 80),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: () {
              // Start new conversation
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildConversationTile(_ChatConversation conversation) {
    return GestureDetector(
      onTap: () => _navigateToChat(conversation),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: conversation.unreadCount > 0
              ? Border.all(color: AppColors.primaryMuted, width: 1.5)
              : Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor,
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar with online indicator
            Stack(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: conversation.avatarColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: conversation.isGroupChat
                        ? const Icon(
                            Icons.group,
                            color: Colors.white,
                            size: 24,
                          )
                        : Text(
                            conversation.name[0].toUpperCase(),
                            style: AppTextStyles.h2.copyWith(
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                if (conversation.isOnline)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            // Conversation details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.name,
                          style: conversation.unreadCount > 0
                              ? AppTextStyles.labelLarge
                              : AppTextStyles.labelLarge.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        conversation.time,
                        style: conversation.unreadCount > 0
                            ? AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              )
                            : AppTextStyles.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (conversation.isGroupChat) ...[
                        Icon(
                          Icons.group,
                          size: 14,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${conversation.memberCount} members',
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                        Container(
                          width: 3,
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          conversation.lastMessage,
                          style: conversation.unreadCount > 0
                              ? AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                )
                              : AppTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Unread badge
            if (conversation.unreadCount > 0) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                ),
                child: Text(
                  conversation.unreadCount > 9
                      ? '9+'
                      : conversation.unreadCount.toString(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatConversation {
  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final bool isGroupChat;
  final int memberCount;
  final Color avatarColor;

  _ChatConversation({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isGroupChat = false,
    this.memberCount = 0,
    this.avatarColor = AppColors.primary,
  });
}
