import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/driver_provider.dart';
import '../../utils/error_handler.dart';
import 'driver_registration_screen.dart';
import 'documents_upload_screen.dart';

class DriverStatusScreen extends StatefulWidget {
  const DriverStatusScreen({super.key});

  @override
  State<DriverStatusScreen> createState() => _DriverStatusScreenState();
}

class _DriverStatusScreenState extends State<DriverStatusScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<DriverProvider>().loadStatus());
  }

  @override
  Widget build(BuildContext context) {
    final driver = context.watch<DriverProvider>();
    final status = driver.verificationStatus;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Driver Account Status')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildStatusCard(status, driver.status),
        ),
      ),
    );
  }

  Widget _buildStatusCard(String status, Map<String, dynamic>? statusData) {
    if (status == 'none') {
      return _card(
        Icons.person_add_outlined,
        'Become a Driver',
        'Share your intercity trips and save fuel costs. Easy registration!',
        Colors.blue,
        'Register Now',
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverRegistrationScreen())),
      );
    }
    
    if (status == 'pending') {
      return _card(
        Icons.access_time_outlined,
        'Review in Progress',
        'Your documents are being verified by our team. This usually takes 24 hours.',
        Colors.orange,
        'Update Documents',
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsUploadScreen())),
      );
    }
    
    if (status == 'approved' || status == 'verified') {
      return _card(
        Icons.verified_user_outlined,
        'Verified Driver',
        'Congratulations! You are now a verified driver. You can start posting rides.',
        Colors.green,
        'Go to Dashboard',
        () => Navigator.pop(context),
      );
    }
    
    if (status == 'rejected') {
      final reason = statusData?['rejection_reason'] ?? 'One or more documents were invalid.';
      return _card(
        Icons.error_outline_rounded,
        'Rejected',
        'Your application was rejected: $reason',
        Colors.red,
        'Resubmit Application',
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverRegistrationScreen())),
      );
    }

    return const CircularProgressIndicator();
  }

  Widget _card(IconData icon, String title, String sub, Color color, String btnText, VoidCallback onTap) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 80, color: color),
          const SizedBox(height: 24),
          Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 12),
          Text(sub, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(btnText)),
          ),
        ],
      ),
    );
  }
}
