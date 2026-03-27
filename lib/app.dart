import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/role_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/home/home_driver_screen.dart';
import 'screens/home/home_passenger_screen.dart';
import 'screens/feed/feed_screen.dart';
import 'screens/rides/my_rides_driver_screen.dart';
import 'screens/rides/my_rides_passenger_screen.dart';
import 'screens/profile/profile_driver_screen.dart';
import 'screens/profile/profile_passenger_screen.dart';
import 'screens/auth/driver_docs_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_text_styles.dart';
import 'utils/app_navigator.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<double> _indicatorAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _indicatorAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    // Listen for external tab switch requests (e.g., "Go to My Rides")
    AppNavigator.tabNotifier.addListener(_onExternalTabSwitch);
  }

  void _onExternalTabSwitch() {
    final idx = AppNavigator.tabNotifier.value;
    if (idx != null && mounted) {
      _onTabTapped(idx);
    }
  }

  @override
  void dispose() {
    AppNavigator.tabNotifier.removeListener(_onExternalTabSwitch);
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    final oldIndex = _currentIndex;
    setState(() => _currentIndex = index);

    _indicatorAnimation = Tween<double>(
      begin: oldIndex.toDouble(),
      end: index.toDouble(),
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _slideController.forward(from: 0);

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isLoggedIn) {
      return const WelcomeScreen();
    }

    return _buildMainShell(context);
  }

  Widget _buildMainShell(BuildContext context) {
    final role = context.watch<RoleProvider>();
    final themeMode = context.watch<ThemeProvider>().themeMode;
    final isDriver = role.isDriver;

    final screens = [
      isDriver
          ? HomeDriverScreen(key: ValueKey('home-driver-$themeMode'))
          : HomePassengerScreen(key: ValueKey('home-passenger-$themeMode')),
      FeedScreen(key: ValueKey('feed-$themeMode')),
      isDriver
          ? MyRidesDriverScreen(key: ValueKey('rides-driver-$themeMode'))
          : MyRidesPassengerScreen(key: ValueKey('rides-passenger-$themeMode')),
      isDriver
          ? ProfileDriverScreen(key: ValueKey('profile-driver-$themeMode'))
          : ProfilePassengerScreen(key: ValueKey('profile-passenger-$themeMode')),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Screen content fills the full body
          TweenAnimationBuilder<double>(
            key: ValueKey(_currentIndex),
            tween: Tween<double>(begin: 0.96, end: 1),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.985 + (0.015 * value),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
          ),
          // Floating nav bar overlaid at bottom — transparent container so it
          // never blocks content behind it
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.transparent,
              child: _GlassmorphicNavBar(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
                isDriver: isDriver,
                slideController: _slideController,
                indicatorAnimation: _indicatorAnimation,
                onRoleSwitch: () => _showRoleSwitchSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRoleSwitchSheet(BuildContext context) {
    final role = context.read<RoleProvider>();
    final targetRole = role.isDriver ? 'Passenger' : 'Driver';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _RoleSwitchSheet(
        targetRole: targetRole,
        isCurrentlyDriver: role.isDriver,
        onSwitch: () {
          Navigator.pop(ctx);
          // Switching to driver: check if driver onboarding is complete
          if (!role.isDriver && !role.hasCompletedDriverOnboarding) {
            // Push to driver docs/onboarding screen instead of just toggling
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const DriverDocsScreen(),
                transitionsBuilder: (_, anim, __, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 350),
              ),
            );
          } else {
            role.toggleRole();
            setState(() => _currentIndex = 0);
          }
        },
      ),
    );
  }
}

// ─── Glassmorphic Floating Nav Bar ───
class _GlassmorphicNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDriver;
  final AnimationController slideController;
  final Animation<double> indicatorAnimation;
  final VoidCallback onRoleSwitch;

  const _GlassmorphicNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.isDriver,
    required this.slideController,
    required this.indicatorAnimation,
    required this.onRoleSwitch,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: bottomPadding + 8,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.glassWhite,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.isDark
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : AppColors.primary.withValues(alpha: 0.25),
                width: AppColors.isDark ? 1.5 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowColorDark,
                  blurRadius: 50,
                  offset: const Offset(0, 15),
                  spreadRadius: -5,
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 6),
                ),
                if (!AppColors.isDark)
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.8),
                    blurRadius: 1,
                    offset: const Offset(0, -1),
                    spreadRadius: 0,
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  inactiveIcon: Icons.home_outlined,
                  label: 'Home',
                  isActive: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
                _NavItem(
                  index: 1,
                  icon: Icons.explore_rounded,
                  inactiveIcon: Icons.explore_outlined,
                  label: 'Feed',
                  isActive: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
                // Center role switch button
                _CenterButton(
                  isDriver: isDriver,
                  onTap: onRoleSwitch,
                ),
                _NavItem(
                  index: 2,
                  icon: Icons.route_rounded,
                  inactiveIcon: Icons.route_outlined,
                  label: 'Rides',
                  isActive: currentIndex == 2,
                  onTap: () => onTap(2),
                ),
                _NavItem(
                  index: 3,
                  icon: Icons.person_rounded,
                  inactiveIcon: Icons.person_outlined,
                  label: 'Profile',
                  isActive: currentIndex == 3,
                  onTap: () => onTap(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final int index;
  final IconData icon;
  final IconData inactiveIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.inactiveIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: widget.isActive ? 42 : 36,
                height: widget.isActive ? 42 : 36,
                decoration: BoxDecoration(
                  color: widget.isActive
                      ? AppColors.primarySurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(widget.isActive ? 14 : 12),
                  boxShadow: widget.isActive
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: Tween<double>(begin: 0.6, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: child,
                    );
                  },
                  child: Icon(
                    widget.isActive ? widget.icon : widget.inactiveIcon,
                    key: ValueKey(widget.isActive),
                    size: widget.isActive ? 26 : 22,
                    color: widget.isActive
                        ? AppColors.primary
                        : AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                style: AppTextStyles.navLabel.copyWith(
                  color: widget.isActive
                      ? AppColors.primary
                      : AppColors.textTertiary,
                  fontWeight:
                      widget.isActive ? FontWeight.w700 : FontWeight.w500,
                  fontSize: widget.isActive ? 10.5 : 10,
                ),
                child: Text(widget.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterButton extends StatefulWidget {
  final bool isDriver;
  final VoidCallback onTap;

  const _CenterButton({required this.isDriver, required this.onTap});

  @override
  State<_CenterButton> createState() => _CenterButtonState();
}

class _CenterButtonState extends State<_CenterButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: Tween(begin: 0.5, end: 1.0).animate(animation),
                child: ScaleTransition(scale: animation, child: child),
              );
            },
            child: Icon(
              widget.isDriver
                  ? Icons.swap_horiz_rounded
                  : Icons.swap_horiz_rounded,
              key: ValueKey(widget.isDriver),
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Role Switch Bottom Sheet ───
class _RoleSwitchSheet extends StatelessWidget {
  final String targetRole;
  final bool isCurrentlyDriver;
  final VoidCallback onSwitch;

  const _RoleSwitchSheet({
    required this.targetRole,
    required this.isCurrentlyDriver,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),
          // Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCurrentlyDriver
                  ? Icons.person_rounded
                  : Icons.drive_eta_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Switch to $targetRole?',
            style: AppTextStyles.h1,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              isCurrentlyDriver
                  ? 'You\'ll see passenger features like searching and booking rides.'
                  : 'You\'ll be able to post rides and manage ride requests as a driver.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onSwitch,
              child: Text('Yes, switch to $targetRole'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Stay as ${isCurrentlyDriver ? "Driver" : "Passenger"}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
