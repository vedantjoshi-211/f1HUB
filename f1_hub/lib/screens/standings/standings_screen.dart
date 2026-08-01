import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';
import '../../widgets/common/f1_app_bar.dart';
import '../../widgets/common/grid_pit_card.dart';
import '../../widgets/standings/driver_card.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen>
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CHAMPIONSHIP', style: AppTypography.labelMedium.copyWith(letterSpacing: 2.0, color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text('STANDINGS', style: AppTypography.displayMedium.copyWith(fontSize: 32)),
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
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      children: [
        _buildLeaderCard(),
        const SizedBox(height: 16),
        _buildDriversFullOrder(),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildLeaderCard() {
    final leader = DummyData.championshipLeader;
    final second = DummyData.drivers[1]; // P2 driver
    final gap = leader.points - second.points;

    return GridPitCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(leader.name.split(' ').last.substring(0, 3).toUpperCase(), style: AppTypography.displayMedium),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(leader.name, style: AppTypography.titleMedium),
                        Text('1 · ${leader.team}', style: AppTypography.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${leader.points}', style: AppTypography.displayMedium.copyWith(color: AppColors.f1Red)),
                  Text('PTS', style: AppTypography.labelSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Championship Battle
          Container(
            height: 24,
            width: double.infinity,
            decoration: const BoxDecoration(color: Color(0xFF242424)),
            child: Row(
              children: [
                Expanded(
                  flex: 54,
                  child: Container(color: AppColors.redBull), // Approximation based on Red Bull vs McLaren
                ),
                Container(width: 1, color: Colors.white),
                Expanded(
                  flex: 46,
                  child: Container(color: AppColors.mclaren),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${leader.name.split(' ').last.substring(0, 3).toUpperCase()} ${leader.points}', style: AppTypography.labelSmall.copyWith(color: AppColors.redBull)),
              Text('Δ $gap PTS', style: AppTypography.labelSmall.copyWith(color: Colors.white)),
              Text('${second.name.split(' ').last.substring(0, 3).toUpperCase()} ${second.points}', style: AppTypography.labelSmall.copyWith(color: AppColors.mclaren)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriversFullOrder() {
    return GridPitCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: DummyData.drivers.asMap().entries.map((entry) {
          final index = entry.key;
          final driver = entry.value;
          final isLast = index == DummyData.drivers.length - 1;
          final gap = index == 0 ? '--' : '-${DummyData.championshipLeader.points - driver.points}';
          final teamColor = Color(int.parse('FF${driver.teamColor.replaceAll('#', '')}', radix: 16));

          return GestureDetector(
            onTap: () => _navigateToDriverDetail(context, index),
            child: Container(
              decoration: BoxDecoration(
                border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xB31F1F1F))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text('${index + 1}', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  Expanded(
                    child: Row(
                      children: [
                        Container(width: 3, height: 32, color: teamColor),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(driver.name, style: AppTypography.titleMedium),
                            Text(driver.team, style: AppTypography.labelSmall.copyWith(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 44, child: Text('${driver.wins}W', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  SizedBox(width: 44, child: Text(gap, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                  SizedBox(width: 44, child: Text('${driver.points}', style: AppTypography.headlineSmall, textAlign: TextAlign.right)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildConstructorsTab() {
    final leaderPts = DummyData.teams.first.points;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: DummyData.teams.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final team = DummyData.teams[index];
        final teamColor = Color(int.parse('FF${team.teamColor.replaceAll('#', '')}', radix: 16));
        final ratio = team.points / leaderPts;
        
        return GridPitCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(width: 24, child: Text('${index + 1}', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary, fontSize: 18))),
              Container(width: 4, height: 40, color: teamColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(team.name.toUpperCase(), style: AppTypography.headlineSmall),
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
                  Text('${team.points}', style: AppTypography.displayMedium.copyWith(fontSize: 24)),
                  Text('PTS', style: AppTypography.labelSmall.copyWith(fontSize: 10)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToDriverDetail(BuildContext context, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DriverDetailScreen(
          driver: DummyData.drivers[index],
          position: index + 1,
        ),
      ),
    );
  }
}

// =============================================================================
// DRIVER DETAIL SCREEN
// =============================================================================

class DriverDetailScreen extends StatelessWidget {
  final Driver driver;
  final int position;

  const DriverDetailScreen({
    super.key,
    required this.driver,
    required this.position,
  });

  Color get _teamColor {
    final hex = driver.teamColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  Color get _positionColor {
    if (position == 1) return AppColors.racingGold;
    if (position == 2) return AppColors.racingSilver;
    if (position == 3) return AppColors.racingBronze;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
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
                      _teamColor.withOpacity(0.3),
                      AppColors.backgroundPrimary,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Background large driver number
                    Positioned(
                      right: -10,
                      bottom: 0,
                      child: Opacity(
                        opacity: 0.06,
                        child: Text(
                          '#${driver.number}',
                          style: AppTypography.displayLarge.copyWith(
                            fontSize: 120,
                            color: _teamColor,
                          ),
                        ),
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
                              Text(driver.flag,
                                  style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  driver.name,
                                  style: AppTypography.displayMedium,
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
                                  color: _teamColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: _teamColor.withOpacity(0.5),
                                      width: 1),
                                ),
                                child: Text(
                                  driver.team,
                                  style: AppTypography.titleSmall
                                      .copyWith(color: _teamColor),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundElevated,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '#${driver.number}',
                                  style: AppTypography.titleSmall,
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
                          color: _positionColor.withOpacity(0.3), width: 1),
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
                                _bigStat('${driver.points}', 'POINTS',
                                    AppColors.textPrimary),
                                _bigStat('${driver.wins}', 'WINS',
                                    AppColors.racingGold),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  _sectionLabel('2025 SEASON STATS'),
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
                      _statCard('${driver.podiums}', 'PODIUMS',
                          Icons.workspace_premium, AppColors.racingGold),
                      _statCard('${driver.poles}', 'POLE POSITIONS',
                          Icons.speed, AppColors.f1Red),
                      _statCard('${driver.wins}', 'RACE WINS',
                          Icons.emoji_events, AppColors.racingGold),
                      _statCard(
                          driver.nationality,
                          'NATIONALITY',
                          Icons.flag,
                          AppColors.tealAccent),
                    ],
                  ),

                  const SizedBox(height: 20),
                  _sectionLabel('BIOGRAPHY'),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                          color: AppColors.border, width: 0.5),
                    ),
                    child: Text(
                      driver.bio,
                      style: AppTypography.bodyMedium
                          .copyWith(height: 1.6),
                    ),
                  ),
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
                Text(value, style: AppTypography.headlineSmall.copyWith(fontSize: 18)),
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
