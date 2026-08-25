import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../services/ad_service.dart';
import '../../services/in_app_update_service.dart';
import '../race/race_weekend_screen.dart';
import '../schedule/schedule_screen.dart';
import '../standings/standings_screen.dart';
import '../paddock/paddock_screen.dart';
import '_home_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Check for Play Store updates after first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        InAppUpdateService.instance.checkForUpdate(context);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('tabIndex')) {
        _selectedIndex = args['tabIndex'] as int;
      }
      _initialized = true;
      // Preload interstitial ready for PIT WALL tap
      AdService.instance.preloadInterstitialAd();
    }
  }

  List<Widget> get _screens => const [
    HomeTab(),
    ScheduleScreen(),
    RaceWeekendScreen(),
    StandingsScreen(),
    PaddockScreen(),
  ];

  void _onItemTapped(int index) {
    HapticFeedback.lightImpact();
    // Show interstitial ad when user taps PIT WALL (index 2)
    if (index == 2 && _selectedIndex != 2) {
      AdService.instance.showInterstitialAd(onAdDismissed: () {
        if (mounted) setState(() => _selectedIndex = 2);
      });
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildBottomNav() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 60 + bottomPadding,
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A), // Very dark background
        border: Border(
          top: BorderSide(color: Color(0xFF1A1A1A), width: 1),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildNavItem(0, Icons.home_outlined, 'HOME'),
              _buildNavItem(1, Icons.flag_outlined, 'RACES'),
              const SizedBox(width: 64), // Space for central button
              _buildNavItem(3, Icons.emoji_events_outlined, 'STANDINGS'),
              _buildNavItem(4, Icons.sports_esports_outlined, 'PADDOCK'),
            ],
          ),
          // Central PIT WALL Button
          Positioned(
            top: -24,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _onItemTapped(2),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: ShapeDecoration(
                        color: const Color(0xFFFF8000), // McLaren orange style
                        shape: BeveledRectangleBorder(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        shadows: [
                          BoxShadow(
                            color: const Color(0xFFFF8000).withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.sensors,
                        color: Colors.black,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'PIT WALL',
                      style: AppTypography.labelSmall.copyWith(
                        color: _selectedIndex == 2
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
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

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 70, // Fixed width for consistent spacing
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.f1Red : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
