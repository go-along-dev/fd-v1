import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class RideSearchMapScreen extends StatefulWidget {
  final bool isFrom;

  const RideSearchMapScreen({super.key, this.isFrom = true});

  @override
  State<RideSearchMapScreen> createState() => _RideSearchMapScreenState();
}

class _RideSearchMapScreenState extends State<RideSearchMapScreen>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnim;
  late Animation<double> _pulseAnim;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  // Default center: Mumbai
  LatLng _selectedLocation = const LatLng(19.0760, 72.8777);
  String _selectedAddress = '';

  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _showResults = false;
  bool _isPinPlaced = false;
  bool _showSavedPlaces = false;
  final List<Map<String, dynamic>> _savedPlaces = [
    {'name': 'Home', 'address': 'Andheri West, Mumbai', 'lat': 19.1366, 'lon': 72.8295},
    {'name': 'Work', 'address': 'BKC, Bandra East, Mumbai', 'lat': 19.0679, 'lon': 72.8687},
    {'name': 'Gym', 'address': 'Powai, Mumbai', 'lat': 19.1176, 'lon': 72.9060},
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Force rebuild on theme change
    AppColors.updateBrightness(Theme.of(context).brightness);
  }

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _slideAnim = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    );
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _pulseController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _searchNominatim(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showResults = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'GoAlongApp/1.0'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _searchResults = data
              .map((item) => {
                    'name': item['display_name'] as String,
                    'lat': double.parse(item['lat'] as String),
                    'lon': double.parse(item['lon'] as String),
                  })
              .toList();
          _showResults = _searchResults.isNotEmpty;
          _isSearching = false;
        });
      } else {
        setState(() => _isSearching = false);
      }
    } catch (_) {
      setState(() => _isSearching = false);
    }
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    final location = LatLng(result['lat'] as double, result['lon'] as double);
    final name = result['name'] as String;

    setState(() {
      _selectedLocation = location;
      _selectedAddress = name;
      _searchController.text = name;
      _showResults = false;
      _isPinPlaced = true;
    });

    _mapController.move(location, 15.0);
    _searchFocus.unfocus();
    HapticFeedback.selectionClick();
  }

  void _onMapTap(TapPosition tapPosition, LatLng latlng) {
    setState(() {
      _selectedLocation = latlng;
      _selectedAddress =
          '${latlng.latitude.toStringAsFixed(5)}, ${latlng.longitude.toStringAsFixed(5)}';
      _searchController.text = _selectedAddress;
      _isPinPlaced = true;
      _showResults = false;
    });
    _searchFocus.unfocus();
    HapticFeedback.lightImpact();
  }

  void _selectSavedPlace(Map<String, dynamic> place) {
    final location = LatLng(place['lat'] as double, place['lon'] as double);
    final address = place['address'] as String;
    setState(() {
      _selectedLocation = location;
      _selectedAddress = address;
      _searchController.text = address;
      _isPinPlaced = true;
      _showResults = false;
    });
    _mapController.move(location, 15.0);
    _searchFocus.unfocus();
    HapticFeedback.selectionClick();
  }

  void _onDone() {
    if (_selectedAddress.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a location',
            style: AppTextStyles.body.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.pop(context, {
      'address': _selectedAddress,
      'lat': _selectedLocation.latitude,
      'lon': _selectedLocation.longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor =
        widget.isFrom ? AppColors.primary : AppColors.error;
    final String label =
        widget.isFrom ? 'Pick-up Location' : 'Drop-off Location';

    return Scaffold(
      body: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 13.0,
              onTap: _onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.goalong',
                tileBuilder: (context, widget, tile) {
                  if (AppColors.isDark) {
                    return ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.9, 0.0, 0.0, 0, -20,
                        0.0, 0.9, 0.0, 0, -20,
                        0.0, 0.0, 0.9, 0, -20,
                        0, 0, 0, 1, 0,
                      ]),
                      child: widget,
                    );
                  }
                  return widget;
                },
              ),
              if (_isPinPlaced)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedLocation,
                      width: 44,
                      height: 44,
                      child: ScaleTransition(
                        scale: _pulseAnim,
                        child: Container(
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.45),
                                blurRadius: 14,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Crosshair hint when no pin placed yet
          if (!_isPinPlaced)
            IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      size: 32,
                      color: accentColor.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),

          // Floating overlay
          SafeArea(
            child: Column(
              children: [
                // Top search panel
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -1),
                      end: Offset.zero,
                    ).animate(_slideAnim),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppTheme.rXl),
                      child: BackdropFilter(
                        filter:
                            ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.isDark
                                ? AppColors.surface.withValues(alpha: 0.95)
                                : Colors.white.withValues(alpha: 0.93),
                            borderRadius:
                                BorderRadius.circular(AppTheme.rXl),
                            border: Border.all(
                              color: AppColors.isDark
                                  ? AppColors.border.withValues(alpha: 0.8)
                                  : Colors.white.withValues(alpha: 0.5),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadowColor,
                                blurRadius: 25,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              // Back + title
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () =>
                                        Navigator.pop(context),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius:
                                            BorderRadius.circular(
                                                AppTheme.rSm),
                                        border: Border.all(
                                            color: AppColors.border),
                                      ),
                                      child: Icon(
                                        Icons
                                            .arrow_back_ios_new_rounded,
                                        size: 16,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(label,
                                        style: AppTextStyles.h2),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Search field
                              Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).inputDecorationTheme.fillColor,
                                  borderRadius:
                                      BorderRadius.circular(
                                          AppTheme.rMd),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 12),
                                      child: Icon(
                                        Icons.search_rounded,
                                        size: 20,
                                        color: accentColor,
                                      ),
                                    ),
                                    Expanded(
                                      child: TextField(
                                        controller:
                                            _searchController,
                                        focusNode: _searchFocus,
                                        style: AppTextStyles.body
                                            .copyWith(
                                                color: AppColors
                                                    .textPrimary),
                                        decoration: InputDecoration(
                                          hintText:
                                              'Search for a place...',
                                          hintStyle: AppTextStyles
                                              .body
                                              .copyWith(
                                                  color: AppColors
                                                      .textTertiary),
                                          border: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets
                                                  .symmetric(
                                                      horizontal: 10,
                                                      vertical: 12),
                                        ),
                                        onChanged: (value) {
                                          Future.delayed(
                                            const Duration(
                                                milliseconds: 500),
                                            () {
                                              if (_searchController
                                                      .text ==
                                                  value) {
                                                _searchNominatim(
                                                    value);
                                              }
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    if (_isSearching)
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            right: 12),
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child:
                                              CircularProgressIndicator(
                                                  strokeWidth: 2),
                                        ),
                                      )
                                    else if (_searchController
                                        .text.isNotEmpty)
                                      GestureDetector(
                                        onTap: () {
                                          _searchController.clear();
                                          setState(() {
                                            _searchResults = [];
                                            _showResults = false;
                                          });
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              right: 12),
                                          child: Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                              color: AppColors
                                                  .textTertiary),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Search results
                              if (_showResults &&
                                  _searchResults.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Container(
                                  constraints: const BoxConstraints(
                                      maxHeight: 220),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppTheme.rMd),
                                    border: Border.all(
                                        color: AppColors.border),
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    itemCount: _searchResults.length,
                                    separatorBuilder: (_, __) =>
                                        Divider(
                                      height: 1,
                                      color: AppColors.border
                                          .withValues(alpha: 0.5),
                                    ),
                                    itemBuilder: (context, index) {
                                      final result =
                                          _searchResults[index];
                                      return GestureDetector(
                                        onTap: () =>
                                            _selectSearchResult(
                                                result),
                                        child: Container(
                                          padding:
                                              const EdgeInsets
                                                  .symmetric(
                                                  horizontal: 14,
                                                  vertical: 12),
                                          color: Colors.transparent,
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration:
                                                    BoxDecoration(
                                                  color: accentColor
                                                      .withValues(
                                                          alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                              AppTheme
                                                                  .rSm),
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .location_on_rounded,
                                                  size: 16,
                                                  color: accentColor,
                                                ),
                                              ),
                                              const SizedBox(
                                                  width: 10),
                                              Expanded(
                                                child: Text(
                                                  result['name']
                                                      as String,
                                                  style: AppTextStyles
                                                      .bodySmall
                                                      .copyWith(
                                                          color: AppColors
                                                              .textPrimary),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow
                                                          .ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],

                              // Tip text when no results shown
                              if (!_showResults) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                        Icons.touch_app_rounded,
                                        size: 14,
                                        color: AppColors.textTertiary),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Tap on the map to pin a location',
                                      style: AppTextStyles.caption
                                          .copyWith(
                                              color: AppColors
                                                  .textTertiary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => setState(
                                      () => _showSavedPlaces = !_showSavedPlaces),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius:
                                          BorderRadius.circular(AppTheme.rMd),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.bookmark_border_rounded,
                                          size: 18,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Saved Places',
                                            style: AppTextStyles.labelSmall.copyWith(
                                              color: AppColors.textSecondary,
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          _showSavedPlaces
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons.keyboard_arrow_down_rounded,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_showSavedPlaces) ...[
                                  const SizedBox(height: 8),
                                  ..._savedPlaces.map((place) => GestureDetector(
                                      onTap: () => _selectSavedPlace(place),
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(AppTheme.rMd),
                                          border: Border.all(color: AppColors.border),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySurface,
                                                borderRadius:
                                                    BorderRadius.circular(AppTheme.rSm),
                                              ),
                                              child: const Icon(
                                                Icons.bookmark_rounded,
                                                size: 16,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    place['name'] as String,
                                                    style: AppTextStyles.labelMedium,
                                                  ),
                                                  Text(
                                                    place['address'] as String,
                                                    style: AppTextStyles.caption,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Done button
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    MediaQuery.of(context).padding.bottom + 24,
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppTheme.rXl),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                          sigmaX: 15, sigmaY: 15),
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: _isPinPlaced
                              ? AppColors.primaryGradient
                              : null,
                          color: _isPinPlaced
                              ? null
                              : (AppColors.isDark
                                  ? AppColors.surface.withValues(alpha: 0.9)
                                  : Colors.white.withValues(alpha: 0.85)),
                          borderRadius: BorderRadius.circular(
                              AppTheme.rXl),
                          border: Border.all(
                            color: _isPinPlaced
                                ? Colors.transparent
                                : AppColors.border,
                          ),
                          boxShadow: _isPinPlaced
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : [],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _onDone,
                            borderRadius: BorderRadius.circular(
                                AppTheme.rXl),
                            child: Center(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isPinPlaced
                                        ? Icons.check_circle_rounded
                                        : Icons
                                            .location_searching_rounded,
                                    color: _isPinPlaced
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _isPinPlaced
                                        ? 'Done — Use this location'
                                        : 'Select a location first',
                                    style: AppTextStyles.button
                                        .copyWith(
                                            color: _isPinPlaced
                                                ? Colors.white
                                                : AppColors
                                                    .textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
