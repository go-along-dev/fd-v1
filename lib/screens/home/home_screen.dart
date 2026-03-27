import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'home_passenger_screen.dart';
import 'home_driver_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.select((AuthProvider auth) => auth.userRole);
    
    if (role == 'driver') {
      return const HomeDriverScreen();
    } else {
      return const HomePassengerScreen();
    }
  }
}
