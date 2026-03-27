import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../providers/wallet_provider.dart';
import 'withdrawal_screen.dart';
import 'add_money_screen.dart';

class WalletScreen extends StatefulWidget {
  final bool isDriver;
  const WalletScreen({super.key, this.isDriver = false});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletProvider>().loadWallet();
      context.read<WalletProvider>().loadTransactions();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: MediaQuery.of(context).padding.top),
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
                            child: Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.textPrimary),
                          ),
                        ),
                        const Spacer(),
                        Text('Wallet', style: AppTextStyles.h3),
                        const Spacer(),
                        const SizedBox(width: 38),
                      ],
                    ),
                  ),

                  // Balance card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.rXl),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Balance',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\u20B9${wallet.balance.toStringAsFixed(0)}',
                            style: AppTextStyles.displayLarge.copyWith(
                              color: Colors.white,
                              fontSize: 40,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _balanceStat('Received', '\u20B9${((wallet.wallet?['total_received'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
                              Container(
                                width: 1,
                                height: 30,
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                              _balanceStat('Withdrawn', '\u20B9${((wallet.wallet?['total_withdrawn'] as num?)?.toDouble() ?? 0).toStringAsFixed(0)}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action buttons — driver sees only Withdraw; passenger sees only Add Money
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: widget.isDriver
                        ? SizedBox(
                            width: double.infinity,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const WithdrawalScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                                  border: Border.all(color: AppColors.primary, width: 1.5),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_upward,
                                        size: 18, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Withdraw',
                                      style: AppTextStyles.button
                                          .copyWith(color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AddMoneyScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.rFull),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add,
                                        size: 18, color: Colors.white),
                                    const SizedBox(width: 6),
                                    Text('Add Money',
                                        style: AppTextStyles.button),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Transaction history
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Transaction History', style: AppTextStyles.h3),
                  ),
                  const SizedBox(height: 12),

                  if (wallet.transactions.isEmpty)
                    const Center(child: Text('No transactions yet'))
                  else
                    ...wallet.transactions.asMap().entries.map((entry) {
                      final i = entry.key;
                      final tx = entry.value;
                      final isCredit = tx['type'] == 'credit';
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 400 + (i * 80)),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 15 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowColor,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: isCredit ? AppColors.successBg : AppColors.errorBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                                size: 18,
                                color: isCredit ? AppColors.success : AppColors.error,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tx['description'] ?? 'Transaction', style: AppTextStyles.labelMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    tx['created_at'] != null ? tx['created_at'].toString().substring(0, 10) : 'N/A', 
                                    style: AppTextStyles.caption
                                  ),
                                ],
                              ),
                            ),
                              Text(
                                '\u20B9${tx['amount'] ?? 0}',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: isCredit ? AppColors.success : AppColors.error,
                                ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _balanceStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
