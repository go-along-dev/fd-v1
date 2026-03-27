import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../providers/ride_provider.dart';
import '../../utils/error_handler.dart';

class RidePassengersScreen extends StatefulWidget {
  final String rideId;
  const RidePassengersScreen({super.key, required this.rideId});

  @override
  State<RidePassengersScreen> createState() => _RidePassengersScreenState();
}

class _RidePassengersScreenState extends State<RidePassengersScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  void _loadBookings() async {
    setState(() => _loading = true);
    final results = await context.read<RideProvider>().getRideBookings(widget.rideId);
    setState(() {
      _bookings = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passengers')),
      body: _loading 
        ? const Center(child: CircularProgressIndicator())
        : _bookings.isEmpty
          ? const Center(child: Text('No passengers yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _bookings.length,
              itemBuilder: (context, index) {
                final b = _bookings[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(b['passenger_name'] ?? 'Passenger'),
                    subtitle: Text('Seats: ${b['seats_booked']} | Pickup: ${b['pickup_address'] ?? 'Source'}'),
                    trailing: Text('₹${b['fare_amount']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                );
              },
            ),
    );
  }
}
