import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../providers/ride_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class RideSearchScreen extends StatefulWidget {
  const RideSearchScreen({super.key});

  @override
  State<RideSearchScreen> createState() => _RideSearchScreenState();
}

class _RideSearchScreenState extends State<RideSearchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final _mapController = MapController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  bool _showSearchPanel = false;
  bool _isSearchingFrom = true;
  List<_PlaceSuggestion> _suggestions = [];
  bool _loadingSuggestions = false;
  _PlaceSuggestion? _fromPlace;
  _PlaceSuggestion? _toPlace;
  bool _showResults = false;
  bool _searchingRides = false;

  final List<_RecentSearch> _recentSearches = [
    _RecentSearch(title: 'Andheri Station', subtitle: 'Mumbai, Maharashtra'),
    _RecentSearch(title: 'Bandra Kurla Complex', subtitle: 'Mumbai, Maharashtra'),
    _RecentSearch(title: 'Powai Lake', subtitle: 'Mumbai, Maharashtra'),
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
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _searchPlaces(String query) async {
    if (query.length < 3) {
      setState(() => _suggestions = []);
      return;
    }
    setState(() => _loadingSuggestions = true);
    try {
      final data = await context.read<RideProvider>().geocodeAddress(query);
      setState(() {
        _suggestions = data
            .map((e) => _PlaceSuggestion(
                  name: e['display_name'] ?? e['name'] ?? '',
                  lat: (e['lat'] as num?)?.toDouble() ??
                      double.tryParse(e['lat']?.toString() ?? '') ??
                      0,
                  lon: (e['lon'] as num?)?.toDouble() ??
                      double.tryParse(e['lon']?.toString() ?? '') ??
                      0,
                ))
            .toList();
      });
    } catch (_) {}
    setState(() => _loadingSuggestions = false);
  }

  void _selectSuggestion(_PlaceSuggestion place) {
    setState(() {
      if (_isSearchingFrom) {
        _fromPlace = place;
        _fromController.text = place.shortName;
      } else {
        _toPlace = place;
        _toController.text = place.shortName;
      }
      _suggestions = [];
    });
    if (_fromPlace != null && _toPlace != null) {
      _mapController.move(
        LatLng(_fromPlace!.lat, _fromPlace!.lon),
        12,
      );
    }
  }

  Future<void> _onSearchRides() async {
    if (_fromPlace == null || _toPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select both pickup and drop locations',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.rMd)),
        ),
      );
      return;
    }
    
    // Call the search api
    String date = DateTime.now().toIso8601String().split('T').first;
    setState(() => _searchingRides = true);
    try {
      await context.read<RideProvider>().searchRides(
        srcLat: _fromPlace!.lat,
        srcLng: _fromPlace!.lon,
        dstLat: _toPlace!.lat,
        dstLng: _toPlace!.lon,
        date: date,
        seats: 1,
      );
    } finally {
      if (mounted) {
        setState(() => _searchingRides = false);
      }
    }

    setState(() {
      _showSearchPanel = false;
      _showResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(19.0760, 72.8777),
              initialZoom: 13,
              onTap: (_, __) {
                if (_showSearchPanel) {
                  setState(() => _showSearchPanel = false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.goalong.app',
              ),
              if (_fromPlace != null || _toPlace != null)
                MarkerLayer(
                  markers: [
                    if (_fromPlace != null)
                      Marker(
                        point: LatLng(_fromPlace!.lat, _fromPlace!.lon),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.circle,
                            color: AppColors.primary, size: 18),
                      ),
                    if (_toPlace != null)
                      Marker(
                        point: LatLng(_toPlace!.lat, _toPlace!.lon),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: AppColors.error, size: 28),
                      ),
                  ],
                ),
            ],
          ),

          // Floating search bar (collapsed)
          if (!_showSearchPanel)
            Positioned(
              top: topPadding + 12,
              left: 20,
              right: 20,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: GestureDetector(
                    onTap: () => setState(() => _showSearchPanel = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppTheme.rXl),
                        boxShadow: AppTheme.shadowLg,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded,
                              color: AppColors.primary, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _fromPlace != null && _toPlace != null
                                  ? '${_fromPlace!.shortName} -> ${_toPlace!.shortName}'
                                  : 'Where to?',
                              style: _fromPlace != null
                                  ? AppTextStyles.body
                                      .copyWith(color: AppColors.textPrimary)
                                  : AppTextStyles.body,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.rSm),
                            ),
                            child: const Icon(Icons.tune_rounded,
                                color: AppColors.primary, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Expanded search panel
          if (_showSearchPanel)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showSearchPanel = false),
                child: Container(color: Colors.black26),
              ),
            ),
          if (_showSearchPanel)
            Positioned(
              top: topPadding,
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildSearchPanel(),
            ),

              if (_showResults && !_showSearchPanel)
            DraggableScrollableSheet(
              controller: _sheetController,
              initialChildSize: 0.4,
              minChildSize: 0.15,
              maxChildSize: 0.85,
              builder: (context, scrollController) {
                final load = context.watch<RideProvider>().loading;
                final res = context.watch<RideProvider>().searchResults;

                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    boxShadow: AppTheme.shadowXl,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Row(
                          children: [
                            Text('Available Rides',
                                style: AppTextStyles.h2),
                            const Spacer(),
                            if (!load) Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface,
                                borderRadius:
                                    BorderRadius.circular(AppTheme.rFull),
                              ),
                              child: Text(
                                '${res.length} found',
                                style: AppTextStyles.labelSmall
                                    .copyWith(color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: load
                            ? const Center(child: CircularProgressIndicator())
                            : res.isEmpty
                                ? const Center(child: Text('No rides found for this route'))
                                : ListView.builder(
                                    controller: scrollController,
                                    padding: const EdgeInsets.fromLTRB(
                                        20, 8, 20, 120),
                                    itemCount: res.length,
                                    itemBuilder: (ctx, i) =>
                                        _buildRideResultCard(res[i], i),
                                  ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSearchPanel() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.rXl),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _showSearchPanel = false),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Text('Plan your ride', style: AppTextStyles.h3),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // From / To fields
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildLocationField(
                  controller: _fromController,
                  hint: 'Pickup location',
                  icon: Icons.circle,
                  iconColor: AppColors.primary,
                  iconSize: 12,
                  isFrom: true,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: Column(
                    children: List.generate(
                      3,
                      (_) => Container(
                        width: 2,
                        height: 6,
                        margin: const EdgeInsets.symmetric(vertical: 1),
                        color: AppColors.border,
                      ),
                    ),
                  ),
                ),
                _buildLocationField(
                  controller: _toController,
                  hint: 'Drop-off location',
                  icon: Icons.location_on_rounded,
                  iconColor: AppColors.error,
                  iconSize: 20,
                  isFrom: false,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Search button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _searchingRides ? null : _onSearchRides,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.rFull),
                  ),
                  elevation: 0,
                ),
                child: _searchingRides
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text('Search Rides', style: AppTextStyles.buttonLarge),
                        ],
                      ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Suggestions or Recent searches
          Flexible(
            child: _suggestions.isNotEmpty || _loadingSuggestions
                ? _buildSuggestionsList()
                : _buildRecentSearches(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color iconColor,
    required double iconSize,
    required bool isFrom,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.rMd),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, color: iconColor, size: iconSize),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onTap: () => setState(() => _isSearchingFrom = isFrom),
              onChanged: _searchPlaces,
              style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
                filled: false,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              onPressed: () {
                controller.clear();
                setState(() {
                  if (isFrom) _fromPlace = null;
                  if (!isFrom) _toPlace = null;
                  _suggestions = [];
                });
              },
              icon: Icon(Icons.close_rounded,
                  size: 18, color: AppColors.textTertiary),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList() {
    if (_loadingSuggestions) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.primary),
          ),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _suggestions.length,
      separatorBuilder: (_, __) =>
          Divider(color: AppColors.borderLight, height: 1),
      itemBuilder: (ctx, i) {
        final s = _suggestions[i];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.rSm),
            ),
            child:
                const Icon(Icons.place_rounded, color: AppColors.primary, size: 20),
          ),
          title: Text(s.shortName,
              style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(s.name,
              style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => _selectSuggestion(s),
        );
      },
    );
  }

  Widget _buildRecentSearches() {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child:
              Text('Recent Searches', style: AppTextStyles.labelSmall),
        ),
        ..._recentSearches.map((r) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTheme.rSm),
                ),
                child: Icon(Icons.history_rounded,
                    color: AppColors.textTertiary, size: 18),
              ),
              title: Text(r.title, style: AppTextStyles.labelLarge),
              subtitle: Text(r.subtitle, style: AppTextStyles.caption),
              onTap: () {
                final field =
                    _isSearchingFrom ? _fromController : _toController;
                field.text = r.title;
                _searchPlaces(r.title);
              },
            )),
      ],
    );
  }

  Widget _buildRideResultCard(dynamic ride, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 100),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, '/ride-detail', arguments: ride);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.cardDecoration,
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primarySurface,
                    child: Text(
                      ride.driverName.isNotEmpty ? ride.driverName[0] : 'U',
                      style: AppTextStyles.h3
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ride.driverName.isNotEmpty ? ride.driverName : 'Unknown Driver',
                            style: AppTextStyles.labelLarge),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                color: AppColors.star, size: 16),
                            const SizedBox(width: 4),
                            Text('${ride.driverRating}',
                                style: AppTextStyles.bodySmall),
                            const SizedBox(width: 8),
                            Expanded(child: Text("${ride.carModel}",
                                style: AppTextStyles.caption, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('₹${ride.earnings ?? 0}',
                          style: AppTextStyles.price),
                      Text(ride.time,
                          style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppTheme.rSm),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_seat_rounded,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text('${ride.totalSeats - ride.bookedSeats} seats available',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.primary)),
                    const Spacer(),
                    Text('View Details',
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        size: 12, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceSuggestion {
  final String name;
  final double lat;
  final double lon;

  _PlaceSuggestion({required this.name, required this.lat, required this.lon});

  String get shortName {
    final parts = name.split(',');
    return parts.length > 1
        ? '${parts[0].trim()}, ${parts[1].trim()}'
        : parts[0].trim();
  }
}

class _RecentSearch {
  final String title;
  final String subtitle;
  _RecentSearch({required this.title, required this.subtitle});
}
