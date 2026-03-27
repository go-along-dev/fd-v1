import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';

import '../../providers/auth_provider.dart';
import '../../providers/driver_provider.dart';

import '../driver/driver_status_screen.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<DriverProvider>().loadProfile();
      context.read<DriverProvider>().loadStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final driver = context.watch<DriverProvider>();
    final user = auth.currentUser;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Colors.red),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileCard(user),
            const SizedBox(height: 32),
            _buildActionSection(driver, auth),
            const SizedBox(height: 32),
             _buildMenuItem(Icons.settings_outlined, 'Settings', () {}),
             _buildMenuItem(Icons.help_outline, 'Help & Support', () {}),
             _buildMenuItem(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
             _buildMenuItem(Icons.info_outline, 'About GoAlong', () {}),
             const SizedBox(height: 48),
             Text('Version 1.0.0', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(dynamic user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
      child: Column(
        children: [
          CircleAvatar(radius: 40, backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: const Icon(Icons.person, size: 40, color: AppColors.primary)),
          const SizedBox(height: 16),
          Text(user?.name ?? 'Anonymous User', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(user?.phone ?? '+91 0000000000', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 16),
          _buildRoleBadge(user?.role ?? 'passenger'),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    final isDriver = role == 'driver';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(color: isDriver ? Colors.blue.withValues(alpha: 0.1) : Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(role.toUpperCase(), style: TextStyle(color: isDriver ? Colors.blue : Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildActionSection(DriverProvider driver, AuthProvider auth) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          if (auth.userRole == 'passenger')
            _buildMenuItem(Icons.directions_car_outlined, 'Become a Driver', () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverStatusScreen()));
            }),
          if (auth.userRole == 'driver')
            _buildMenuItem(Icons.verified_user_outlined, 'Driver Verification Status', () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverStatusScreen()));
            }),
          const Divider(height: 1),
          _buildMenuItem(Icons.account_balance_wallet_outlined, 'Wallet & Earnings', () {
             // Home screen already has wallet for driver, but can link here too
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: onTap,
    );
  }
}
