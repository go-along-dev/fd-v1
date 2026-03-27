import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [
    _ChatMessage(text: null, isSent: false, timestamp: 'Today, 8:00 AM'),
    _ChatMessage(text: 'Hey! Is there still space for one more?', isSent: false, time: '8:10 AM', senderName: 'Priya S. (Passenger)'),
    _ChatMessage(text: 'Yes! 2 seats available. Meeting at Andheri gate 2.', isSent: true, time: '8:12 AM', senderName: 'You (Driver)'),
    _ChatMessage(text: 'Perfect. I\'ll be there at 8:40.', isSent: false, time: '8:13 AM', senderName: 'Priya S. (Passenger)'),
    _ChatMessage(text: 'Great, I\'ll ping when 5 mins away.', isSent: true, time: '8:14 AM', senderName: 'You (Driver)'),
    _ChatMessage(text: 'Any payment preference?', isSent: false, time: '8:16 AM', senderName: 'Priya S. (Passenger)'),
    _ChatMessage(text: 'Wallet or UPI works.', isSent: true, time: '8:17 AM', senderName: 'You (Driver)'),
    _ChatMessage(text: null, isSent: false, timestamp: 'Just now'),
    _ChatMessage(text: 'On my way!', isSent: false, time: '8:38 AM', senderName: 'Priya S. (Passenger)'),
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

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(text: text, isSent: true, time: 'Now'));
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showChatInfo() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            MediaQuery.of(context).padding.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title + creation date
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary,
                      child: Text('R', style: AppTextStyles.h2.copyWith(color: Colors.white)),
                    ),
                    const SizedBox(height: 12),
                    Text('Ride Chat', style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text(
                      'Created Today, 8:00 AM',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Members',
                style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),

              // Member list
              _buildMemberTile(
                initial: 'A',
                color: AppColors.primary,
                name: 'Abhinav Kumar',
                role: 'Driver',
              ),
              const SizedBox(height: 10),
              _buildMemberTile(
                initial: 'P',
                color: const Color(0xFF9B59B6),
                name: 'Priya S.',
                role: 'Passenger',
              ),
              const SizedBox(height: 10),
              _buildMemberTile(
                initial: 'R',
                color: const Color(0xFFE67E22),
                name: 'Rahul M.',
                role: 'Passenger',
              ),

              const SizedBox(height: 28),

              // Leave Chat button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Left the chat', style: AppTextStyles.button),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.rSm),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.exit_to_app_rounded, color: AppColors.error, size: 20),
                  label: Text(
                    'Leave Chat',
                    style: AppTextStyles.button.copyWith(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.rMd),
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

  Widget _buildMemberTile({
    required String initial,
    required Color color,
    required String name,
    required String role,
  }) {
    return Row(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Text(
                initial,
                style: AppTextStyles.labelLarge.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.online,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(role, style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: AppTheme.shadowSm,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppTheme.rMd),
                        ),
                        child: Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Tappable header area (avatar + name)
                    Expanded(
                      child: GestureDetector(
                        onTap: _showChatInfo,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary,
                              child: Text('R', style: AppTextStyles.button),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Ride Chat', style: AppTextStyles.labelLarge),
                                  const SizedBox(height: 1),
                                  Row(
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.online,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text('3 members online', style: AppTextStyles.caption),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _showChatInfo,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppTheme.rMd),
                        ),
                        child: Icon(Icons.more_vert, size: 18, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),

              // Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  itemCount: _messages.length,
                  itemBuilder: (context, i) {
                    final msg = _messages[i];

                    // Timestamp divider
                    if (msg.timestamp != null && msg.text == null) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 300 + (i * 50)),
                        builder: (context, value, child) {
                          return Opacity(opacity: value, child: child);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(AppTheme.rFull),
                              ),
                              child: Text(msg.timestamp!, style: AppTextStyles.caption),
                            ),
                          ),
                        ),
                      );
                    }

                    // Message bubble
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 300 + (i * 50)),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: _buildBubble(msg),
                    );
                  },
                ),
              ),

              // Input bar
              Container(
                padding: EdgeInsets.fromLTRB(
                  16, 10, 16,
                  MediaQuery.of(context).padding.bottom + 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowColor,
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppTheme.rFull),
                        ),
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) => _sendMessage(),
                          style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.send, size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(_ChatMessage msg) {
    final isSent = msg.isSent;
    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSent ? AppColors.primary : AppColors.surface,
          border: isSent ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isSent ? 18 : 4),
            bottomRight: Radius.circular(isSent ? 4 : 18),
          ),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment:
              isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (msg.senderName != null) ...[
              Text(
                msg.senderName!,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: isSent ? Colors.white.withValues(alpha: 0.8) : AppColors.primary,
                ),
              ),
              const SizedBox(height: 3),
            ],
            Text(
              msg.text!,
              style: AppTextStyles.body.copyWith(
                color: isSent ? Colors.white : AppColors.textPrimary,
              ),
            ),
            if (msg.time != null) ...[
              const SizedBox(height: 4),
              Text(
                msg.time!,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  color: isSent
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String? text;
  final bool isSent;
  final String? timestamp;
  final String? time;
  final String? senderName;

  _ChatMessage({this.text, required this.isSent, this.timestamp, this.time, this.senderName});
}
