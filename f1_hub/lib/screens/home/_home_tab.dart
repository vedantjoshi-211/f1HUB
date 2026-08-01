import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';
import '../../widgets/race/race_card.dart';
import '../../widgets/news/news_card.dart';
import '../../widgets/common/tech_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late Timer _timer;
  Duration _timeUntilRace = const Duration(days: 5, hours: 20, minutes: 33, seconds: 10);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          if (_timeUntilRace.inSeconds > 0) {
            _timeUntilRace = _timeUntilRace - const Duration(seconds: 1);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nextRace = DummyData.nextRace;
    return CustomScrollView(
      slivers: [
        // App bar
        SliverAppBar(
          backgroundColor: AppColors.backgroundPrimary,
          pinned: true,
          expandedHeight: 70,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 32, // Slightly smaller to balance with text
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 12),
              Text(
                'F1 Hub',
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined,
                  color: AppColors.textSecondary),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined,
                  color: AppColors.textSecondary),
              onPressed: () {},
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.divider),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- LIVE STATUS BAR ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A))),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.f1Red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'LIVE  ·  FP2 SILVERSTONE /// AIR 21°C /// TRACK 38°C',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('NEXT RACE', 'GRAND PRIX'),
                    const SizedBox(height: 12),
                    // --- NEXT RACE COUNTDOWN HERO ---
                    _buildNextRaceHero(nextRace),
                    const SizedBox(height: 32),

                    // --- SECTION: CHAMPIONSHIP LEADER ---
                    _buildSectionHeader('STANDINGS', 'CHAMPIONSHIP LEADER'),
                    const SizedBox(height: 12),
                    _buildChampionshipLeaderCard(),
                    const SizedBox(height: 32),

                    // --- SECTION: QUICK RESULTS ---
                    _buildSectionHeader('LATEST', 'RECENT RESULTS'),
                    const SizedBox(height: 12),
                    _buildRecentResultsRow(),
                    const SizedBox(height: 32),

                    // --- SECTION: FEATURED NEWS ---
                    _buildSectionHeader('UPDATES', 'BREAKING NEWS'),
                    const SizedBox(height: 12),
                NewsCard(
                  article: DummyData.featuredArticle,
                  isFeatured: true,
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                ...DummyData.news
                    .skip(1)
                    .take(3)
                    .map((a) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: NewsCard(article: a, onTap: () {}),
                        )),

                const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNextRaceHero(RaceEvent race) {
    final d = _timeUntilRace;
    final days = d.inDays;
    final hours = d.inHours.remainder(24).toString().padLeft(2, '0');
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0000), Color(0xFF100808), Color(0xFF0D0D0D)],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.f1Red.withOpacity(0.5), width: 1.5),
        boxShadow: AppShadows.redGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Stack(
          children: [
            // Background decorative element
            Positioned(
              right: -30,
              bottom: -30,
              child: Opacity(
                opacity: 0.04,
                child: Text(
                  race.flag,
                  style: const TextStyle(fontSize: 180),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.f1Red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'NEXT RACE · ROUND ${race.round}',
                          style: AppTypography.liveLabel,
                        ),
                      ),
                      const Spacer(),
                      Text(race.flag, style: const TextStyle(fontSize: 24)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Race name
                  Text(race.name, style: AppTypography.headlineMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 13, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        '${race.circuit} · ${race.city}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Countdown
                  Row(
                    children: [
                      _countdownUnit('$days', 'DAYS'),
                      _countdownSeparator(),
                      _countdownUnit(hours, 'HRS'),
                      _countdownSeparator(),
                      _countdownUnit(minutes, 'MIN'),
                      _countdownSeparator(),
                      _countdownUnit(seconds, 'SEC'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Race date + circuit info row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.06), width: 1),
                    ),
                    child: Row(
                      children: [
                        _infoChip(
                            Icons.calendar_today, race.dateRange),
                        _dividerV(),
                        _infoChip(Icons.speed, race.circuitLength),
                        _dividerV(),
                        _infoChip(Icons.loop, '${race.laps} laps'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _countdownUnit(String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTypography.countdownNumber),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }

  Widget _countdownSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        ':',
        style: AppTypography.countdownNumber.copyWith(
          color: AppColors.f1Red,
          height: 1.1,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: AppColors.textTertiary),
          const SizedBox(width: 5),
          Text(text, style: AppTypography.bodySmall),
        ],
      ),
    );
  }

  Widget _dividerV() {
    return Container(
      width: 1,
      height: 20,
      color: AppColors.divider,
    );
  }

  Widget _buildSectionHeader(String subtitle, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subtitle,
          style: AppTypography.labelMedium.copyWith(
            letterSpacing: 2.0, 
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: AppTypography.displayMedium.copyWith(fontSize: 28),
        ),
      ],
    );
  }

  Widget _buildChampionshipLeaderCard() {
    final leader = DummyData.championshipLeader;
    final Color teamColor = Color(
        int.parse('FF${leader.teamColor.replaceAll('#', '')}', radix: 16));

    return TechCard(
      accentColor: teamColor,
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Position badge
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        'P1',
                        style: AppTypography.titleMedium
                            .copyWith(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Driver info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(leader.flag,
                                style: const TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Text(leader.name,
                                style: AppTypography.headlineSmall),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(leader.team, style: AppTypography.bodyMedium),
                      ],
                    ),
                  ),
                  // Points
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${leader.points}',
                        style: AppTypography.displayMedium
                            .copyWith(color: AppColors.racingGold, fontSize: 28),
                      ),
                      Text('POINTS', style: AppTypography.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentResultsRow() {
    final recent = DummyData.completedRaces.reversed.take(4).toList();
    return SizedBox(
      height: 145,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recent.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => RaceCard(race: recent[i], isCompact: true),
      ),
    );
  }
}
