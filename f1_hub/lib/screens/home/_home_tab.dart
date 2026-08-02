import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../core/utils/app_utils.dart';
import '../../data/models/meeting_model.dart';
import '../../data/models/session_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/live_timing_provider.dart';
import '../../providers/standings_provider.dart';
import '../../providers/timezone_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/news_provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../notifications_screen.dart';
import '../news/news_list_screen.dart';
import '../news/news_widget.dart';
import '../news/news_detail_screen.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  late Timer _timer;
  DateTime _now = getAppNow();

  @override
  void initState() {
    super.initState();
    // Update time every second for countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = getAppNow());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nextRaceSessionAsync = ref.watch(nextRaceSessionProvider);
    final nextMeetingAsync = ref.watch(nextMeetingProvider);
    final latestSessionAsync = ref.watch(latestSessionProvider);
    final completedMeetingsAsync = ref.watch(completedMeetingsProvider);
    final timezone = ref.watch(timezoneProvider);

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
              Image.asset('assets/images/logo.png', height: 32, fit: BoxFit.contain),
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
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                  },
                ),
                if (ref.watch(unreadCountProvider) > 0)
                  Positioned(
                    right: 8,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.f1Red, shape: BoxShape.circle),
                      child: Text(
                        '${ref.watch(unreadCountProvider)}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            PopupMenuButton<AppTimezone>(
              initialValue: ref.watch(timezoneProvider),
              icon: Row(
                children: [
                  Text(
                    ref.watch(timezoneProvider).displayName,
                    style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                ],
              ),
              color: AppColors.backgroundCard,
              onSelected: (AppTimezone tz) {
                ref.read(timezoneProvider.notifier).setTimezone(tz);
              },
              itemBuilder: (BuildContext context) {
                return AppTimezone.values.map((AppTimezone tz) {
                  return PopupMenuItem<AppTimezone>(
                    value: tz,
                    child: Text(tz.displayName, style: const TextStyle(color: Colors.white)),
                  );
                }).toList();
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.f1Red),
              tooltip: 'Sign Out',
              onPressed: () async {
                await AuthService.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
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
              _buildStatusBar(latestSessionAsync),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- NEXT RACE SECTION ---
                    _buildSectionHeader('NEXT RACE', 'GRAND PRIX'),
                    const SizedBox(height: 12),
                    nextRaceSessionAsync.when(
                      data: (session) => nextMeetingAsync.when(
                        data: (meeting) => _buildNextRaceHero(session, meeting, timezone),
                        loading: () => _loadingCard(),
                        error: (_, __) => _buildNextRaceHero(session, null, timezone),
                      ),
                      loading: () => _loadingCard(),
                      error: (e, _) => _errorCard('Failed to load race data', () => ref.refresh(nextRaceSessionProvider)),
                    ),
                    const SizedBox(height: 32),

                    // --- CHAMPIONSHIP LEADER --- (static data — OpenF1 limitation)
                    _buildSectionHeader('STANDINGS', 'CHAMPIONSHIP LEADER'),
                    const SizedBox(height: 12),
                    _buildChampionshipLeaderCard(),
                    const SizedBox(height: 32),

                    // --- RECENT RACES ---
                    _buildSectionHeader('LATEST', 'COMPLETED RACES'),
                    const SizedBox(height: 12),
                    completedMeetingsAsync.when(
                      data: (meetings) => _buildCompletedRacesRow(meetings),
                      loading: () => _loadingCard(height: 120),
                      error: (_, __) => const SizedBox(),
                    ),
                    const SizedBox(height: 32),

                    // --- LATEST NEWS ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionHeader('LATEST', 'F1 NEWS'),
                        TextButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const NewsListScreen()));
                          },
                          child: const Text('SHOW MORE', style: TextStyle(color: AppColors.f1Red)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ref.watch(newsProvider('All')).when(
                      data: (articles) {
                        if (articles.isEmpty) return const SizedBox();
                        return SizedBox(
                          height: 250,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: articles.length > 3 ? 3 : articles.length,
                            itemBuilder: (context, index) {
                              return NewsCardWidget(
                                news: articles[index],
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(news: articles[index])));
                                },
                              );
                            },
                          ),
                        );
                      },
                      loading: () => _loadingCard(height: 250),
                      error: (_, __) => const SizedBox(),
                    ),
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

  Widget _buildStatusBar(AsyncValue<SessionModel?> latestSessionAsync) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A))),
      ),
      child: latestSessionAsync.when(
        data: (session) {
          if (session == null) {
            return Row(children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.textTertiary, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('NO ACTIVE SESSION', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, letterSpacing: 1.5)),
            ]);
          }

          // Check live weather
          final weatherAsync = ref.watch(sessionWeatherProvider(session.sessionKey));
          final weather = weatherAsync.when(data: (w) => w, loading: () => null, error: (_, __) => null);
          final isLive = session.isLive;

          return Row(
            children: [
              Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  color: isLive ? AppColors.f1Red : AppColors.textTertiary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isLive
                      ? 'LIVE  ·  ${session.sessionName.toUpperCase()} ${session.location.toUpperCase()}'
                          '${weather != null ? ' /// AIR ${weather.airTemperature?.toStringAsFixed(0) ?? '--'}°C /// TRACK ${weather.trackTemperature?.toStringAsFixed(0) ?? '--'}°C' : ''}'
                      : '${session.sessionName.toUpperCase()} · ${session.location.toUpperCase()} · ${session.isCompleted ? 'COMPLETED' : 'UPCOMING'}',
                  style: AppTypography.labelSmall.copyWith(
                    color: isLive ? AppColors.textSecondary : AppColors.textTertiary,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        },
        loading: () => Row(children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.textTertiary, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text('LOADING...', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, letterSpacing: 1.5)),
        ]),
        error: (_, __) => const SizedBox(),
      ),
    );
  }

  Widget _buildNextRaceHero(SessionModel? raceSession, MeetingModel? meeting, AppTimezone timezone) {
    // Calculate real countdown to the race session start
    Duration countdown = Duration.zero;
    String raceName = meeting?.meetingName ?? 'Next Grand Prix';
    String location = meeting != null ? '${meeting.circuitShortName} · ${meeting.location}' : '';

    if (raceSession?.dateStart != null) {
      final diff = raceSession!.dateStart!.difference(_now);
      countdown = diff.isNegative ? Duration.zero : diff;
    }

    final d = countdown.inDays;
    final h = countdown.inHours.remainder(24).toString().padLeft(2, '0');
    final m = countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = countdown.inSeconds.remainder(60).toString().padLeft(2, '0');

    final raceDateStr = raceSession?.dateStart != null
        ? '${formatDateTimeInZone(raceSession!.dateStart!, timezone, 'd MMM · HH:mm')} ${timezone.displayName}'
        : '—';

    // Flag removed to prevent rendering issues on Windows

    final roundStr = meeting != null ? 'NEXT RACE' : 'NEXT RACE';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0000), Color(0xFF100808), Color(0xFF0D0D0D)],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.5), width: 1.5),
        boxShadow: AppShadows.redGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.f1Red, borderRadius: BorderRadius.circular(4)),
                        child: Text(roundStr, style: AppTypography.liveLabel),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(raceName, style: AppTypography.headlineMedium),
                  const SizedBox(height: 4),
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(location, style: AppTypography.bodySmall),
                      ],
                    ),
                  const SizedBox(height: 20),

                  // Countdown
                  Row(
                    children: [
                      _countdownUnit('$d', 'DAYS'),
                      _countdownSeparator(),
                      _countdownUnit(h, 'HRS'),
                      _countdownSeparator(),
                      _countdownUnit(m, 'MIN'),
                      _countdownSeparator(),
                      _countdownUnit(s, 'SEC'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Race date
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flag, size: 13, color: AppColors.textTertiary),
                        const SizedBox(width: 6),
                        Text('RACE: $raceDateStr', style: AppTypography.bodySmall),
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

  Widget _buildCompletedRacesRow(List<MeetingModel> meetings) {
    final recent = meetings.reversed.take(4).toList();
    if (recent.isEmpty) {
      return Text('No completed races yet.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary));
    }

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recent.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _buildCompactRaceCard(recent[i]),
      ),
    );
  }

  Widget _buildCompactRaceCard(MeetingModel m) {
    String flag = AppUtils.getFlagEmoji(m.countryCode);

    final dateStr = m.dateStart != null ? DateFormat('d MMM').format(m.dateStart!) : '—';

    return Container(
      width: 130,
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 18)),
              const Spacer(),
              Container(
                width: 6, height: 6,
                decoration: const BoxDecoration(color: AppColors.completed, shape: BoxShape.circle),
              ),
            ],
          ),
          const Spacer(),
          Text(
            m.meetingName,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(dateStr, style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }

  // Championship leader card — from Jolpi API
  Widget _buildChampionshipLeaderCard() {
    final standingsAsync = ref.watch(driverStandingsProvider);
    
    return standingsAsync.when(
      data: (drivers) {
        if (drivers.isEmpty) return const SizedBox.shrink();
        final leader = drivers.first;
        
        final constructorId = leader.constructorId.toLowerCase();
        Color teamColor = AppColors.f1Red;
        if (constructorId.contains('red_bull')) teamColor = const Color(0xFF3671C6);
        else if (constructorId.contains('mclaren')) teamColor = const Color(0xFFFF8000);
        else if (constructorId.contains('ferrari')) teamColor = const Color(0xFFE8002D);
        else if (constructorId.contains('mercedes')) teamColor = const Color(0xFF27F4D2);
        else if (constructorId.contains('aston_martin')) teamColor = const Color(0xFF229971);
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: teamColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
                child: Center(child: Text('P1', style: AppTypography.titleMedium.copyWith(color: Colors.black))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${leader.givenName} ${leader.familyName}', style: AppTypography.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text(leader.constructorName, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(leader.points, style: AppTypography.displayMedium.copyWith(color: AppColors.racingGold, fontSize: 28)),
                  Text('POINTS', style: AppTypography.labelSmall),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildSectionHeader(String subtitle, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(subtitle, style: AppTypography.labelMedium.copyWith(letterSpacing: 2.0, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(title, style: AppTypography.displayMedium.copyWith(fontSize: 28)),
      ],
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
      child: Text(':', style: AppTypography.countdownNumber.copyWith(color: AppColors.f1Red, height: 1.1)),
    );
  }

  Widget _loadingCard({double height = 180}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Center(child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2)),
    );
  }

  Widget _errorCard(String msg, VoidCallback retry) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(msg, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: retry,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.f1Red),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }
}
