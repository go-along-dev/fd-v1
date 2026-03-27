import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final MapController _mapController;
  double _panelHeight = 0.3;
  bool _isPanelExpanded = false;

  // Default location (Bangalore)
  final LatLng _currentLocation = const LatLng(12.9716, 77.5946);

  final List<_NearbyRide> _nearbyRides = const [
    _NearbyRide(
      driverName: 'Rahul K.',
      initial: 'R',
      from: 'Koramangala',
      to: 'Whitefield',
      time: '8:45 AM',
      spots: 2,
      distance: '0.5 km away',
      price: '\$85',
      lat: 12.9352,
      lng: 77.6245,
    ),
    _NearbyRide(
      driverName: 'Sneha M.',
      initial: 'S',
      from: 'Indiranagar',
      to: 'Electronic City',
      time: '9:15 AM',
      spots: 3,
      distance: '1.2 km away',
      price: '\$120',
      lat: 12.9784,
      lng: 77.6408,
    ),
    _NearbyRide(
      driverName: 'Amit P.',
      initial: 'A',
      from: 'HSR Layout',
      to: 'MG Road',
      time: '9:30 AM',
      spots: 4,
      distance: '2.0 km away',
      price: '\$65',
      lat: 12.9116,
      lng: 77.6389,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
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
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // OSM Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 13.0,
              onTap: (_, __) {
                if (_isPanelExpanded) {
                  setState(() {
                    _isPanelExpanded = false;
                    _panelHeight = 0.3;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.goalong.app',
              ),
              // Ride markers
              MarkerLayer(
                markers: [
                  // Current location
                  Marker(
                    point: _currentLocation,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.my_location, size: 16, color: Colors.white),
                    ),
                  ),
                  // Nearby rides
                  ..._nearbyRides.map((ride) => Marker(
                        point: LatLng(ride.lat, ride.lng),
                        width: 36,
                        height: 36,
                        child: GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${ride.driverName}: ${ride.from} → ${ride.to}'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: AppTheme.shadowMd,
                            ),
                            child: const Icon(Icons.directions_car, size: 18, color: AppColors.primary),
                          ),
                        ),
                      )),
                ],
              ),
            ],
          ),

          // Floating search bar at top
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 20,
            right: 20,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/ride-search');
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.rXl),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(AppTheme.rXl),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                        boxShadow: AppTheme.glassShadow,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded, size: 22, color: AppColors.textTertiary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Where are you going?',
                              style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
                            ),
                          ),
                          Container(width: 1, height: 24, color: AppColors.border),
                          const SizedBox(width: 12),
                          Icon(Icons.tune_rounded, size: 20, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // My location FAB
          Positioned(
            bottom: screenHeight * _panelHeight + 16,
            right: 20,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: GestureDetector(
                onTap: () {
                  _mapController.move(_currentLocation, 15);
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppTheme.shadowMd,
                  ),
                  child: const Icon(Icons.my_location_rounded, size: 22, color: AppColors.primary),
                ),
              ),
            ),
          ),

          // Floating bottom panel
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            bottom: 0,
            left: 0,
            right: 0,
            height: screenHeight * _panelHeight,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                setState(() {
                  _panelHeight -= details.delta.dy / screenHeight;
                  _panelHeight = _panelHeight.clamp(0.3, 0.75);
                });
              },
              onVerticalDragEnd: (details) {
                setState(() {
                  if (_panelHeight > 0.5) {
                    _panelHeight = 0.75;
                    _isPanelExpanded = true;
                  } else {
                    _panelHeight = 0.3;
                    _isPanelExpanded = false;
                  }
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowColorDark,
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 6),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderDark,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Nearby Rides', style: AppTextStyles.h2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(AppTheme.rFull),
                            ),
                            child: Text(
                              '${_nearbyRides.length} found',
                              style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Ride list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _nearbyRides.length,
                        itemBuilder: (context, index) {
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(milliseconds: 400 + (index * 100)),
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
                            child: _buildRideListItem(_nearbyRides[index]),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideListItem(_NearbyRide ride) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Viewing ${ride.driverName}\'s ride...'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rLg),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text(
                ride.initial,
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(ride.driverName, style: AppTextStyles.labelLarge),
                      const SizedBox(width: 8),
                      Text(ride.distance, style: AppTextStyles.caption),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 6, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(ride.from, style: AppTextStyles.bodySmall),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 10, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(ride.to, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(ride.price, style: AppTextStyles.price.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text(ride.time, style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyRide {
  final String driverName;
  final String initial;
  final String from;
  final String to;
  final String time;
  final int spots;
  final String distance;
  final String price;
  final double lat;
  final double lng;

  const _NearbyRide({
    required this.driverName,
    required this.initial,
    required this.from,
    required this.to,
    required this.time,
    required this.spots,
    required this.distance,
    required this.price,
    required this.lat,
    required this.lng,
  });
}
