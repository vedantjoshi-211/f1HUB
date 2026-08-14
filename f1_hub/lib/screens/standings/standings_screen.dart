import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/banner_ad_widget.dart';
import '../../widgets/common/grid_pit_card.dart';
import '../../widgets/common/podium_widget.dart';
import '../../core/utils/app_utils.dart';
import '../../providers/standings_provider.dart';
import '../../data/models/driver_standing_model.dart';
import '../../data/models/constructor_standing_model.dart';

class StandingsScreen extends ConsumerStatefulWidget {
  const StandingsScreen({super.key});

  @override
  ConsumerState<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends ConsumerState<StandingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CHAMPIONSHIP', style: AppTypography.labelMedium.copyWith(letterSpacing: 2.0, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text('STANDINGS', style: AppTypography.displayMedium.copyWith(fontSize: 32)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                    onPressed: () {
                      ref.invalidate(driverStandingsProvider);
                      ref.invalidate(constructorStandingsProvider);
                    },
                  ),
                ],
              ),
            ),
            
            // Tab switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: const BoxDecoration(
                    color: Color(0xFFFF8300), // McLaren orange for active tab
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: AppTypography.labelLarge.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                  unselectedLabelStyle: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
                  labelColor: Colors.black,
                  unselectedLabelColor: AppColors.textSecondary,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'DRIVERS'),
                    Tab(text: 'CONSTRUCTORS'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDriversTab(),
                  _buildConstructorsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriversTab() {
    final standingsAsync = ref.watch(driverStandingsProvider);

    return standingsAsync.when(
      data: (drivers) {
        if (drivers.isEmpty) return const Center(child: Text('No standings data available.'));
        
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            _buildPodiumCard(drivers),
            const SizedBox(height: 16),
            // --- BANNER AD between podium cards and driver list ---
            const Center(child: BannerAdWidget()),
            const SizedBox(height: 16),
            _buildDriversFullOrder(drivers),
            const SizedBox(height: 32),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
      error: (e, st) => Center(child: Text('Error loading standings: $e', style: const TextStyle(color: Colors.red))),
    );
  }

  Color _getTeamColor(String constructorId) {
    final id = constructorId.toLowerCase();
    if (id.contains('red_bull')) return const Color(0xFF3671C6);
    if (id.contains('mclaren')) return const Color(0xFFFF8000);
    if (id.contains('ferrari')) return const Color(0xFFE8002D);
    if (id.contains('mercedes')) return const Color(0xFF27F4D2);
    if (id.contains('aston_martin')) return const Color(0xFF229971);
    if (id.contains('alpine')) return const Color(0xFF0093CC);
    if (id.contains('haas')) return const Color(0xFFB6BABD);
    if (id.contains('williams')) return const Color(0xFF64C4FF);
    if (id.contains('sauber') || id.contains('kick')) return const Color(0xFF52E252);
    if (id.contains('rb') || id.contains('racing_bulls')) return const Color(0xFF6692FF);
    return AppColors.f1Red;
  }

  Widget _buildPodiumCard(List<DriverStandingModel> drivers) {
    if (drivers.isEmpty) return const SizedBox.shrink();

    final podiumDrivers = <PodiumDriver>[];
    for (int i = 0; i < drivers.length && i < 3; i++) {
      final d = drivers[i];
      podiumDrivers.add(
        PodiumDriver(
          firstName: d.givenName,
          lastName: d.familyName,
          teamColor: _getTeamColor(d.constructorId),
          pointsOrTime: d.points,
          pointsLabel: 'PTS',
          flagEmoji: AppUtils.getFlagFromNationality(d.nationality),
          position: i + 1,
        ),
      );
    }

    return PodiumWidget(drivers: podiumDrivers);
  }

  Widget _buildDriversFullOrder(List<DriverStandingModel> drivers) {
    if (drivers.isEmpty) return const SizedBox.shrink();
    final leaderPoints = double.tryParse(drivers[0].points) ?? 0;

    return GridPitCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: drivers.asMap().entries.map((entry) {
          final index = entry.key;
          final driver = entry.value;
          final isLast = index == drivers.length - 1;
          
          final driverPts = double.tryParse(driver.points) ?? 0;
          final gap = index == 0 ? '--' : '-${leaderPoints - driverPts}';
          final teamColor = _getTeamColor(driver.constructorId);

          return GestureDetector(
            onTap: () => _navigateToDriverDetail(context, driver, index + 1),
            child: Container(
              decoration: BoxDecoration(
                border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xB31F1F1F))),
                color: Colors.transparent,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text(driver.position, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  Expanded(
                    child: Row(
                      children: [
                        Container(width: 3, height: 32, color: teamColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${driver.givenName} ${driver.familyName}', style: AppTypography.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                              Row(
                                children: [
                                  if (AppUtils.getTeamLogoUrl(driver.constructorId).isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6.0),
                                      child: Image.network(
                                        AppUtils.getTeamLogoUrl(driver.constructorId),
                                        height: 12,
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stackTrace) => const SizedBox(),
                                      ),
                                    ),
                                  Expanded(
                                    child: Text(
                                      '${driver.constructorName}${driver.permanentNumber.isNotEmpty ? '  •  #${driver.permanentNumber}' : ''}',
                                      style: AppTypography.labelSmall.copyWith(fontSize: 10, color: AppColors.textSecondary),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 44, child: Text('${driver.wins}W', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  SizedBox(width: 44, child: Text(gap, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  SizedBox(width: 44, child: Text(driver.points, style: AppTypography.headlineSmall, textAlign: TextAlign.right)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildConstructorsTab() {
    final standingsAsync = ref.watch(constructorStandingsProvider);
    
    return standingsAsync.when(
      data: (teams) {
        if (teams.isEmpty) return const Center(child: Text('No constructor data available.'));
        final leaderPts = double.tryParse(teams[0].points) ?? 0;
        
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: teams.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final team = teams[index];
            final teamColor = _getTeamColor(team.constructorId);
            final pts = double.tryParse(team.points) ?? 0;
            final ratio = leaderPts > 0 ? pts / leaderPts : 0.0;
            
            return GestureDetector(
              onTap: () => _navigateToTeamDetail(context, team, teamColor),
              child: GridPitCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                children: [
                  SizedBox(width: 24, child: Text(team.position, style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 18))),
                  Container(width: 4, height: 40, color: teamColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (AppUtils.getTeamLogoUrl(team.constructorId).isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Image.network(
                                  AppUtils.getTeamLogoUrl(team.constructorId),
                                  height: 20,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => const SizedBox(),
                                ),
                              ),
                            Expanded(
                              child: Text(team.name.toUpperCase(), style: AppTypography.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 4,
                          width: double.infinity,
                          color: const Color(0xFF242424),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: ratio,
                            child: Container(color: teamColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(team.points, style: AppTypography.displayMedium.copyWith(fontSize: 24)),
                      Text('PTS', style: AppTypography.labelSmall.copyWith(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ));
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
      error: (e, _) => Center(child: Text('Error loading constructors: $e', style: const TextStyle(color: Colors.red))),
    );
  }

  void _navigateToTeamDetail(BuildContext context, ConstructorStandingModel team, Color teamColor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeamDetailScreen(
          team: team,
          teamColor: teamColor,
        ),
      ),
    );
  }

  void _navigateToDriverDetail(BuildContext context, DriverStandingModel driver, int position) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverDetailScreen(
          driver: driver,
          position: position,
          teamColor: _getTeamColor(driver.constructorId),
        ),
      ),
    );
  }
}

// =============================================================================
// DRIVER DETAIL SCREEN
// =============================================================================

class DriverDetailScreen extends StatelessWidget {
  final DriverStandingModel driver;
  final int position;
  final Color teamColor;

  const DriverDetailScreen({
    super.key,
    required this.driver,
    required this.position,
    required this.teamColor,
  });

  Color get _positionColor {
    if (position == 1) return AppColors.racingGold;
    if (position == 2) return AppColors.racingSilver;
    if (position == 3) return AppColors.racingBronze;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final initials = driver.familyName.length >= 3 
        ? driver.familyName.substring(0, 3).toUpperCase() 
        : driver.familyName.toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: CustomScrollView(
        slivers: [
          // Hero sliver app bar
          SliverAppBar(
            backgroundColor: AppColors.backgroundPrimary,
            expandedHeight: 240,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      teamColor.withValues(alpha: 0.3),
                      AppColors.backgroundPrimary,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Background initials (replacing number)
                    Positioned(
                      right: -10,
                      bottom: -20,
                      child: Opacity(
                        opacity: 0.06,
                        child: Text(
                          initials,
                          style: AppTypography.displayLarge.copyWith(
                            fontSize: 120,
                            color: teamColor,
                          ),
                        ),
                      ),
                    ),
                    // Driver image
                    Positioned(
                      right: -20,
                      bottom: 0,
                      child: Image.network(
                        AppUtils.getDriverImageUrl(driver.givenName, driver.familyName),
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const SizedBox(),
                      ),
                    ),
                    // Driver info
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${driver.givenName}\n${driver.familyName}'.toUpperCase(),
                                  style: AppTypography.displayMedium.copyWith(height: 1.0),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: teamColor.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: teamColor.withValues(alpha: 0.5),
                                      width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (AppUtils.getTeamLogoUrl(driver.constructorId).isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: Image.network(
                                          AppUtils.getTeamLogoUrl(driver.constructorId),
                                          height: 16,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) => const SizedBox(),
                                        ),
                                      ),
                                    Text(
                                      driver.constructorName,
                                      style: AppTypography.titleSmall
                                          .copyWith(color: teamColor),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Stats grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Championship position hero
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                          color: _positionColor.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 80,
                          decoration: BoxDecoration(
                            color: _positionColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(AppSpacing.radiusLg),
                              bottomLeft:
                                  Radius.circular(AppSpacing.radiusLg),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                              children: [
                                _bigStat('P$position', 'CHAMPIONSHIP', _positionColor),
                                _bigStat(driver.points, 'POINTS',
                                    AppColors.textPrimary),
                                _bigStat(driver.wins, 'WINS',
                                    AppColors.racingGold),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  _sectionLabel('SEASON STATS'),
                  const SizedBox(height: 12),

                  // Stats grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      _statCard(driver.wins, 'RACE WINS',
                          Icons.emoji_events, AppColors.racingGold),
                      _statCard(
                          driver.nationality,
                          'NATIONALITY',
                          Icons.flag,
                          AppColors.tealAccent),
                      if (driver.permanentNumber.isNotEmpty)
                        _statCard(
                            '#${driver.permanentNumber}',
                            'RACING NUMBER',
                            Icons.tag,
                            teamColor),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Center(child: BannerAdWidget()),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigStat(String value, String label, Color valueColor) {
    return Column(
      children: [
        Text(value,
            style: AppTypography.headlineLarge.copyWith(color: valueColor)),
        const SizedBox(height: 4),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }

  Widget _statCard(
      String value, String label, IconData icon, Color iconColor) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: AppTypography.headlineSmall.copyWith(fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(label, style: AppTypography.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.f1Red,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: AppTypography.labelLarge),
      ],
    );
  }
}

// =============================================================================
// TEAM DETAIL SCREEN
// =============================================================================

class TeamDetailScreen extends ConsumerWidget {
  final ConstructorStandingModel team;
  final Color teamColor;

  const TeamDetailScreen({
    super.key,
    required this.team,
    required this.teamColor,
  });

  Color get _positionColor {
    final position = int.tryParse(team.position) ?? 0;
    if (position == 1) return AppColors.racingGold;
    if (position == 2) return AppColors.racingSilver;
    if (position == 3) return AppColors.racingBronze;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driversAsync = ref.watch(driverStandingsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: CustomScrollView(
        slivers: [
          // Hero sliver app bar
          SliverAppBar(
            backgroundColor: AppColors.backgroundPrimary,
            expandedHeight: 220,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      teamColor.withValues(alpha: 0.3),
                      AppColors.backgroundPrimary,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Background large logo watermark
                    if (AppUtils.getTeamLogoUrl(team.constructorId).isNotEmpty)
                      Positioned(
                        right: -30,
                        bottom: -30,
                        child: Opacity(
                          opacity: 0.05,
                          child: Image.network(
                            AppUtils.getTeamLogoUrl(team.constructorId),
                            width: 300,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => const SizedBox(),
                          ),
                        ),
                      ),
                    
                    // Team Info
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (AppUtils.getTeamLogoUrl(team.constructorId).isNotEmpty)
                            Image.network(
                              AppUtils.getTeamLogoUrl(team.constructorId),
                              height: 60,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => const SizedBox(),
                            ),
                          const SizedBox(height: 16),
                          Text(
                            team.name.toUpperCase(),
                            style: AppTypography.displayMedium.copyWith(height: 1.0, fontSize: 36),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Stats grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Championship position hero
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: _positionColor.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 5,
                          height: 80,
                          decoration: BoxDecoration(
                            color: _positionColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(AppSpacing.radiusLg),
                              bottomLeft: Radius.circular(AppSpacing.radiusLg),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _bigStat('P${team.position}', 'CHAMPIONSHIP', _positionColor),
                                _bigStat(team.points, 'POINTS', AppColors.textPrimary),
                                _bigStat(team.wins, 'WINS', AppColors.racingGold),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  _sectionLabel('TEAM INFO'),
                  const SizedBox(height: 12),

                  // Stats grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: [
                      _statCard(team.wins, 'RACE WINS', Icons.emoji_events, AppColors.racingGold),
                      _statCard(team.nationality, 'BASE', Icons.flag, AppColors.tealAccent),
                    ],
                  ),

                  const SizedBox(height: 24),
                  _sectionLabel('CURRENT DRIVERS'),
                  const SizedBox(height: 12),
                  
                  driversAsync.when(
                    data: (drivers) {
                      final teamDrivers = drivers.where((d) => d.constructorId == team.constructorId).toList();
                      if (teamDrivers.isEmpty) {
                        return const Center(child: Text('No active drivers found.'));
                      }
                      
                      return Column(
                        children: teamDrivers.map((driver) {
                          final position = int.tryParse(driver.position) ?? 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DriverDetailScreen(
                                      driver: driver,
                                      position: position,
                                      teamColor: teamColor,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundCard,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                  border: Border.all(color: AppColors.border, width: 0.5),
                                ),
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        AppUtils.getDriverImageUrl(driver.givenName, driver.familyName),
                                        height: 50,
                                        width: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          height: 50,
                                          width: 50,
                                          color: teamColor.withValues(alpha: 0.2),
                                          child: Icon(Icons.person, color: teamColor),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${driver.givenName} ${driver.familyName}',
                                            style: AppTypography.titleMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'P${driver.position} • ${driver.points} PTS',
                                            style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
                    error: (e, _) => Text('Error loading drivers: $e', style: const TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(height: 24),
                  const Center(child: BannerAdWidget()),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigStat(String value, String label, Color valueColor) {
    return Column(
      children: [
        Text(value, style: AppTypography.headlineLarge.copyWith(color: valueColor)),
        const SizedBox(height: 4),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color iconColor) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: AppTypography.headlineSmall.copyWith(fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(label, style: AppTypography.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.f1Red,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: AppTypography.labelLarge),
      ],
    );
  }
}
