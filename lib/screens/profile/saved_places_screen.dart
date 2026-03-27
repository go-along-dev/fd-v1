import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

class _SavedPlace {
  String name;
  String address;
  IconData icon;
  Color iconColor;
  Color iconBg;

  _SavedPlace({
    required this.name,
    required this.address,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });
}

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  final List<_SavedPlace> _places = [
    _SavedPlace(
      name: 'Home',
      address: '12, 3rd Cross, Koramangala 5th Block, Bengaluru',
      icon: Icons.home_rounded,
      iconColor: AppColors.primary,
      iconBg: AppColors.primarySurface,
    ),
    _SavedPlace(
      name: 'Work',
      address: 'Prestige Tech Park, Whitefield, Bengaluru',
      icon: Icons.work_rounded,
      iconColor: AppColors.info,
      iconBg: AppColors.infoBg,
    ),
    _SavedPlace(
      name: 'Airport',
      address: 'Kempegowda International Airport, Devanahalli',
      icon: Icons.flight_rounded,
      iconColor: AppColors.warning,
      iconBg: AppColors.warningBg,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showAddPlaceSheet({_SavedPlace? existing, int? index}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppTheme.rXl),
                topRight: Radius.circular(AppTheme.rXl),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderDark,
                      borderRadius: BorderRadius.circular(AppTheme.rFull),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  existing == null ? 'Add New Place' : 'Edit Place',
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: 20),
                Text('Place Name', style: AppTextStyles.labelMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'e.g. Home, Work, Gym',
                    prefixIcon: Icon(Icons.label_outline_rounded, size: 20, color: AppColors.textTertiary),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Address', style: AppTextStyles.labelMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: addrCtrl,
                  maxLines: 2,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Enter full address',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Icon(Icons.location_on_outlined, size: 20, color: AppColors.textTertiary),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () {
                      if (nameCtrl.text.trim().isEmpty || addrCtrl.text.trim().isEmpty) return;
                      setState(() {
                        if (existing != null && index != null) {
                          _places[index].name = nameCtrl.text.trim();
                          _places[index].address = addrCtrl.text.trim();
                        } else {
                          _places.add(_SavedPlace(
                            name: nameCtrl.text.trim(),
                            address: addrCtrl.text.trim(),
                            icon: Icons.place_rounded,
                            iconColor: AppColors.textSecondary,
                            iconBg: AppColors.surfaceVariant,
                          ));
                        }
                      });
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTheme.rFull),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          existing == null ? 'Add Place' : 'Save Changes',
                          style: AppTextStyles.buttonLarge,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _deletePlace(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rLg)),
        title: Text('Remove Place', style: AppTextStyles.h3),
        content: Text(
          'Remove "${_places[index].name}" from your saved places?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _places.removeAt(index));
              Navigator.of(ctx).pop();
            },
            child: Text('Remove', style: AppTextStyles.labelMedium.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: _places.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          itemCount: _places.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) => _buildPlaceCard(_places[i], i),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
                boxShadow: AppTheme.shadowSm,
                border: Border.all(color: AppColors.borderLight, width: 1),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text('Saved Places', style: AppTextStyles.h2)),
          GestureDetector(
            onTap: () => _showAddPlaceSheet(),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.rFull),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  const SizedBox(width: 4),
                  Text('Add', style: AppTextStyles.button),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceCard(_SavedPlace place, int index) {
    return Container(
      decoration: AppTheme.cardDecoration,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: place.iconBg,
                borderRadius: BorderRadius.circular(AppTheme.rMd),
              ),
              child: Icon(place.icon, size: 22, color: place.iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: AppTextStyles.labelLarge),
                  const SizedBox(height: 3),
                  Text(
                    place.address,
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _showAddPlaceSheet(existing: place, index: index),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: const Icon(Icons.edit_rounded, size: 16, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _deletePlace(index),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(AppTheme.rSm),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.error),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.place_outlined,
                size: 48,
                color: AppColors.primaryMuted,
              ),
            ),
            const SizedBox(height: 24),
            Text('No Saved Places', style: AppTextStyles.h2),
            const SizedBox(height: 8),
            Text(
              'Save your favourite locations for quick access during rides.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () => _showAddPlaceSheet(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.rFull),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text('Add Your First Place', style: AppTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
