import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// A location picker widget using OpenStreetMap with flutter_map.
/// Features a draggable pin, search input, and confirm button.
class MapPicker extends StatefulWidget {
  /// Initial center location for the map
  final LatLng? initialLocation;

  /// Initial zoom level
  final double initialZoom;

  /// Callback when location is confirmed
  final void Function(LatLng location, String? address)? onLocationSelected;

  /// Callback when location changes (while dragging)
  final void Function(LatLng location)? onLocationChanged;

  /// Whether to show the current location marker
  final bool showCurrentLocation;

  /// Current device location (if available)
  final LatLng? currentLocation;

  /// Search hint text
  final String searchHint;

  /// Confirm button label
  final String confirmButtonLabel;

  /// Whether to show the search overlay
  final bool showSearchOverlay;

  const MapPicker({
    super.key,
    this.initialLocation,
    this.initialZoom = 15.0,
    this.onLocationSelected,
    this.onLocationChanged,
    this.showCurrentLocation = true,
    this.currentLocation,
    this.searchHint = 'Search for a location...',
    this.confirmButtonLabel = 'Confirm Location',
    this.showSearchOverlay = true,
  });

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker>
    with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _pinBounceAnim;

  // Default location (Bangalore, India)
  static const LatLng _defaultLocation = LatLng(12.9716, 77.5946);

  late LatLng _selectedLocation;
  bool _isDragging = false;
  bool _isSearchFocused = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Mock search results
  final List<_SearchResult> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation =
        widget.initialLocation ?? widget.currentLocation ?? _defaultLocation;
    _mapController = MapController();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );

    _pinBounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -20.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -20.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    ));

    _animController.forward();

    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onMapMove(MapCamera camera) {
    setState(() {
      _selectedLocation = camera.center;
      _isDragging = true;
    });
    widget.onLocationChanged?.call(_selectedLocation);
  }

  void _onMapMoveEnd(MapCamera camera) {
    setState(() => _isDragging = false);
    widget.onLocationChanged?.call(_selectedLocation);
  }

  void _onConfirmLocation() {
    widget.onLocationSelected?.call(_selectedLocation, null);
  }

  void _onMyLocationPressed() {
    final target = widget.currentLocation ?? _defaultLocation;
    _mapController.move(target, widget.initialZoom);
    setState(() => _selectedLocation = target);
  }

  void _onSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults.clear();
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    // Mock search - in a real app, call a geocoding API
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults
          ..clear()
          ..addAll([
            _SearchResult(
              name: 'Koramangala',
              address: 'Koramangala, Bangalore',
              location: const LatLng(12.9352, 77.6245),
            ),
            _SearchResult(
              name: 'Indiranagar',
              address: 'Indiranagar, Bangalore',
              location: const LatLng(12.9784, 77.6408),
            ),
            _SearchResult(
              name: 'Whitefield',
              address: 'Whitefield, Bangalore',
              location: const LatLng(12.9698, 77.7500),
            ),
          ]);
      });
    });
  }

  void _selectSearchResult(_SearchResult result) {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _searchResults.clear();
      _selectedLocation = result.location;
    });
    _mapController.move(result.location, widget.initialZoom);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;

    return Stack(
      children: [
        // OSM Map
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _selectedLocation,
            initialZoom: widget.initialZoom,
            onMapEvent: (event) {
              if (event is MapEventMove) {
                _onMapMove(event.camera);
              } else if (event is MapEventMoveEnd) {
                _onMapMoveEnd(event.camera);
              }
            },
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            // Map tiles
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.goalong.app',
            ),
            // Current location marker
            if (widget.showCurrentLocation && widget.currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.currentLocation!,
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.info,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.info.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),

        // Center pin (stationary, map moves under it)
        Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: AnimatedBuilder(
              animation: _pinBounceAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _isDragging ? -15 : _pinBounceAnim.value),
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pin shadow
                  AnimatedOpacity(
                    opacity: _isDragging ? 0.3 : 0.15,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: _isDragging ? 16 : 12,
                      height: _isDragging ? 8 : 6,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  // Pin
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: Matrix4.translationValues(
                      0,
                      _isDragging ? -8 : 0,
                      0,
                    ),
                    child: _buildMapPin(),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Search overlay
        if (widget.showSearchOverlay)
          Positioned(
            top: topPadding + 12,
            left: 16,
            right: 16,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  // Search input
                  _buildSearchInput(),
                  // Search results
                  if (_searchResults.isNotEmpty || _isSearching)
                    _buildSearchResults(),
                ],
              ),
            ),
          ),

        // My location FAB
        Positioned(
          right: 16,
          bottom: 100 + mediaQuery.padding.bottom,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: _buildMyLocationButton(),
          ),
        ),

        // Confirm button
        Positioned(
          left: 20,
          right: 20,
          bottom: 24 + mediaQuery.padding.bottom,
          child: FadeTransition(
            opacity: _fadeAnim,
            child: _buildConfirmButton(),
          ),
        ),
      ],
    );
  }

  Widget _buildMapPin() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowGreen,
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
          // Inner dot
          Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          // Pin tail
          Positioned(
            bottom: -8,
            child: CustomPaint(
              size: const Size(16, 12),
              painter: _PinTailPainter(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.rXl),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: _isSearchFocused ? 0.95 : 0.88),
            borderRadius: BorderRadius.circular(AppTheme.rXl),
            border: Border.all(
              color: _isSearchFocused
                  ? AppColors.primary
                  : Colors.white.withValues(alpha: 0.4),
              width: _isSearchFocused ? 2 : 1,
            ),
            boxShadow: AppTheme.glassShadow,
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: 22,
                color: _isSearchFocused
                    ? AppColors.primary
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    hintStyle: AppTextStyles.body.copyWith(
                      color: AppColors.textTertiary,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: _onSearch,
                ),
              ),
              if (_searchController.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.rLg),
        child: _isSearching
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _searchResults.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) {
                  final result = _searchResults[index];
                  return _SearchResultTile(
                    result: result,
                    onTap: () => _selectSearchResult(result),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildMyLocationButton() {
    return _FloatingActionButton(
      icon: Icons.my_location_rounded,
      onPressed: _onMyLocationPressed,
    );
  }

  Widget _buildConfirmButton() {
    return _ConfirmButton(
      label: widget.confirmButtonLabel,
      onPressed: _onConfirmLocation,
    );
  }
}

/// Custom painter for pin tail
class _PinTailPainter extends CustomPainter {
  final Color color;

  _PinTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Internal floating action button
class _FloatingActionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _FloatingActionButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_FloatingActionButton> createState() => _FloatingActionButtonState();
}

class _FloatingActionButtonState extends State<_FloatingActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: AppTheme.shadowMd,
          ),
          child: Icon(
            widget.icon,
            size: 22,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// Internal confirm button
class _ConfirmButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _ConfirmButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppTheme.rFull),
            boxShadow: _isPressed
                ? []
                : [
                    BoxShadow(
                      color: AppColors.shadowGreen,
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: AppTextStyles.buttonLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Search result tile widget
class _SearchResultTile extends StatefulWidget {
  final _SearchResult result;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.result,
    required this.onTap,
  });

  @override
  State<_SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<_SearchResultTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: _isPressed ? AppColors.surfaceVariant : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.rSm),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.result.name,
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.result.address,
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
    );
  }
}

/// Search result model
class _SearchResult {
  final String name;
  final String address;
  final LatLng location;

  const _SearchResult({
    required this.name,
    required this.address,
    required this.location,
  });
}
