import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/session_model.dart';
import '../../data/models/position_model.dart';
import '../../data/models/weather_model.dart';
import '../../data/models/race_control_model.dart';
import '../../data/models/stint_model.dart';
import '../../data/models/pit_model.dart';
import '../../data/models/driver_model.dart';
import '../../providers/live_timing_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/driver_provider.dart';
import '../../providers/timezone_provider.dart';
import '../../core/utils/time_utils.dart';
import '../../core/utils/app_utils.dart';
import '../../widgets/common/podium_widget.dart';

class RaceWeekendScreen extends ConsumerWidget {
  const RaceWeekendScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestSessionAsync = ref.watch(latestSessionProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: latestSessionAsync.when(
          data: (session) {
            if (session == null) {
              return _buildNoSession();
            }
            // If the session hasn't started yet, show an upcoming screen
            if (session.isUpcoming) {
              return _buildUpcomingSession(ref, session);
            }
            return _buildSessionContent(ref, session);
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.f1Red),
          ),
          error: (e, _) => _buildError(
            e.toString(),
            () => ref.refresh(latestSessionProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildNoSession() {
    return ListView(
      children: [
        const PitwallCountdownBanner(),
        const SizedBox(height: 40),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sensors_off,
                size: 48,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: 16),
              Text(
                'NO ACTIVE LIVE SESSION NOW',
                style: AppTypography.headlineSmall,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Check back during the live session time displayed above to see real-time timing & positions.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingSession(WidgetRef ref, SessionModel session) {
    final timezone = ref.watch(timezoneProvider);
    final sessionsAsync = ref.watch(sessionsForMeetingProvider(session.meetingKey));
    final dateStr = session.dateStart != null
        ? formatDateTimeInZone(session.dateStart!, timezone, 'EEE d MMM · HH:mm')
        : '—';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Next session card
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A0000), Color(0xFF100808), Color(0xFF0D0D0D)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.6))),
                child: Text(
                  'NEXT UP',
                  style: AppTypography.liveLabel.copyWith(color: AppColors.f1Red),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                session.sessionName.toUpperCase(),
                style: AppTypography.displayMedium.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 4),
              Text(
                '${session.location} · ${session.countryName}',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 6),
                  Text(
                    '$dateStr ${timezone.displayName}',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Live timing data will appear automatically when the session begins.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Session schedule for this weekend
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(width: 3, height: 16, color: AppColors.f1Red),
              const SizedBox(width: 10),
              Text(
                'WEEKEND SCHEDULE',
                style: AppTypography.labelMedium.copyWith(
                  letterSpacing: 2.0,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        sessionsAsync.when(
          data: (sessions) => Column(
            children: sessions.map((s) {
              final isNext = s.sessionKey == session.sessionKey;
              final sDateStr = s.dateStart != null
                  ? formatDateTimeInZone(s.dateStart!, timezone, 'EEE d MMM · HH:mm')
                  : '—';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isNext
                      ? AppColors.f1Red.withValues(alpha: 0.1)
                      : AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isNext ? AppColors.f1Red.withValues(alpha: 0.4) : AppColors.divider,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.sessionName,
                        style: AppTypography.bodyMedium.copyWith(
                          color: isNext ? AppColors.textPrimary : AppColors.textSecondary,
                          fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      '$sDateStr ${timezone.displayName}',
                      style: AppTypography.bodySmall.copyWith(
                        color: isNext ? AppColors.f1Red : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
          error: (_, __) => const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildError(String msg, VoidCallback retry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.f1Red, size: 48),
          const SizedBox(height: 12),
          Text('Failed to load', style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: retry,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.f1Red),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionContent(WidgetRef ref, SessionModel session) {
    final sessionKey = session.sessionKey;
    final positionsAsync = ref.watch(livePositionsProvider(sessionKey));
    final weatherAsync = ref.watch(sessionWeatherProvider(sessionKey));
    final raceControlAsync = ref.watch(raceControlProvider(sessionKey));
    final stintsAsync = ref.watch(stintsProvider(sessionKey));
    final pitsAsync = ref.watch(pitsProvider(sessionKey));
    final driversAsync = ref.watch(latestDriversProvider);
    final timezone = ref.watch(timezoneProvider);

    // Use stale driver data while a new poll is loading to prevent flickering
    // back to showing raw driver numbers (#16) between refreshes.
    final drivers = driversAsync.asData?.value ?? [];

    return RefreshIndicator(
      color: AppColors.f1Red,
      backgroundColor: AppColors.backgroundCard,
      onRefresh: () async {
        // Increment the trigger — all stream providers will immediately
        // re-poll without destroying their state (no blank flash).
        ref.read(pitwallRefreshTriggerProvider.notifier).state++;
        // Brief wait so the refresh indicator is visible to user
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: CustomScrollView(
        slivers: [
          // Mini Countdown Banner removed as requested

          // Header
          SliverToBoxAdapter(
            child: _buildHeroHeader(
              session,
              weatherAsync.asData?.value,
              timezone,
            ),
          ),

          // 1. Live Positions
          _buildSectionHeader(
            session.isCompleted ? 'FINAL CLASSIFICATION' : 'LIVE POSITIONS',
          ),
          SliverToBoxAdapter(
            child: positionsAsync.when(
              data: (positions) => _buildPositionsList(positions, drivers, session),
              loading: () => positionsAsync.asData?.value != null
                  ? _buildPositionsList(positionsAsync.asData!.value, drivers, session)
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.f1Red),
                      ),
                    ),
              error: (_, __) => positionsAsync.asData?.value != null
                  ? _buildPositionsList(positionsAsync.asData!.value, drivers, session)
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Positions and other data will be available after session.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
            ),
          ),

          // 2. Track Conditions (Weather)
          _buildSectionHeader('TRACK CONDITIONS'),
          SliverToBoxAdapter(
            child: weatherAsync.when(
              data: (w) => w != null
                  ? _buildWeatherCard(w)
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Weather data will be available after session.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
              loading: () => weatherAsync.asData?.value != null
                  ? _buildWeatherCard(weatherAsync.asData!.value!)
                  : const SizedBox(),
              error: (_, __) => const SizedBox(),
            ),
          ),

          // 3. Tyre Strategy
          _buildSectionHeader('TYRE STRATEGY'),
          SliverToBoxAdapter(
            child: stintsAsync.when(
              data: (stints) => _buildTyreStints(stints, drivers),
              loading: () => stintsAsync.asData?.value != null
                  ? _buildTyreStints(stintsAsync.asData!.value, drivers)
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.f1Red),
                      ),
                    ),
              error: (_, __) => stintsAsync.asData?.value != null
                  ? _buildTyreStints(stintsAsync.asData!.value, drivers)
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Tyre strategy data will be available after session.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
            ),
          ),

          // 4. Race Control
          _buildSectionHeader('RACE CONTROL'),
          SliverToBoxAdapter(
            child: raceControlAsync.when(
              data: (msgs) => _buildRaceControl(msgs, timezone, session),
              loading: () => raceControlAsync.asData?.value != null
                  ? _buildRaceControl(raceControlAsync.asData!.value, timezone, session)
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.f1Red),
                      ),
                    ),
              error: (_, __) => raceControlAsync.asData?.value != null
                  ? _buildRaceControl(raceControlAsync.asData!.value, timezone, session)
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Race control messages will be available after session.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
            ),
          ),

          // 5. Other Info (Session Schedule)
          _buildSectionHeader('SESSION SCHEDULE'),
          SliverToBoxAdapter(
            child: _buildSessionSchedule(ref, session, timezone),
          ),

          // 6. Pit Stops
          _buildSectionHeader('PIT STOPS'),
          SliverToBoxAdapter(
            child: pitsAsync.when(
              data: (pits) => _buildPitStops(pits, drivers),
              loading: () => pitsAsync.asData?.value != null
                  ? _buildPitStops(pitsAsync.asData!.value, drivers)
                  : const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.f1Red),
                      ),
                    ),
              error: (_, __) => pitsAsync.asData?.value != null
                  ? _buildPitStops(pitsAsync.asData!.value, drivers)
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Pit stop data will be available after session.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
        child: Row(
          children: [
            Container(width: 3, height: 16, color: AppColors.f1Red),
            const SizedBox(width: 10),
            Text(
              title,
              style: AppTypography.labelMedium.copyWith(
                letterSpacing: 2.0,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(
    SessionModel session,
    WeatherModel? weather,
    AppTimezone timezone,
  ) {
    final isLive = session.isLive;
    final dateStr = session.dateStart != null
        ? '${formatDateTimeInZone(session.dateStart!, timezone, 'EEE d MMM · HH:mm')} ${timezone.displayName}'
        : '—';

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0000), Color(0xFF100808), Color(0xFF0D0D0D)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLive
              ? AppColors.f1Red.withValues(alpha: 0.7)
              : AppColors.divider,
          width: isLive ? 1.5 : 1,
        ),
        boxShadow: isLive ? AppShadows.redGlow : null,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isLive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  color: AppColors.f1Red,
                  child: Text('LIVE', style: AppTypography.liveLabel),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(
                    session.isCompleted ? 'COMPLETED' : 'UPCOMING',
                    style: AppTypography.liveLabel.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              const Spacer(),
              if (weather != null)
                Text(
                  '${weather.airTemperature?.toStringAsFixed(0) ?? '--'}°C AIR · ${weather.trackTemperature?.toStringAsFixed(0) ?? '--'}°C TRACK',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 1,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            session.sessionName.toUpperCase(),
            style: AppTypography.displayMedium.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 4),
          Text(
            session.meetingKey > 0
                ? '${session.location} · ${session.countryName}'
                : session.countryName,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule,
                size: 13,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 5),
              Text(dateStr, style: AppTypography.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionSchedule(
    WidgetRef ref,
    SessionModel latestSession,
    AppTimezone timezone,
  ) {
    final sessionsAsync = ref.watch(
      sessionsForMeetingProvider(latestSession.meetingKey),
    );
    return sessionsAsync.when(
      data: (sessions) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: sessions
                .map((s) => _buildSessionTile(s, timezone))
                .toList(),
          ),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(color: AppColors.f1Red),
        ),
      ),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildSessionTile(SessionModel session, AppTimezone timezone) {
    final isLive = session.isLive;
    final isCompleted = session.isCompleted;
    final Color statusColor = isLive
        ? AppColors.f1Red
        : isCompleted
        ? AppColors.textTertiary
        : AppColors.textSecondary;

    final dateStr = session.dateStart != null
        ? '${formatDateTimeInZone(session.dateStart!, timezone, 'EEE, HH:mm')} ${timezone.displayName}'
        : '—';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isLive
            ? AppColors.f1Red.withValues(alpha: 0.08)
            : AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isLive
              ? AppColors.f1Red.withValues(alpha: 0.4)
              : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.sessionName.toUpperCase(),
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: AppTypography.bodySmall.copyWith(color: statusColor),
                ),
              ],
            ),
          ),
          if (isLive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: AppColors.f1Red,
              child: Text('LIVE', style: AppTypography.liveLabel),
            )
          else if (isCompleted)
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.textTertiary,
              size: 18,
            )
          else
            const Icon(Icons.schedule, color: AppColors.textTertiary, size: 18),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(WeatherModel w) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: w.isRaining
              ? Colors.blue.withValues(alpha: 0.4)
              : AppColors.divider,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _weatherItem(
            Icons.thermostat,
            '${w.airTemperature?.toStringAsFixed(1) ?? '--'}°C',
            'AIR',
          ),
          _weatherItem(
            Icons.local_fire_department,
            '${w.trackTemperature?.toStringAsFixed(1) ?? '--'}°C',
            'TRACK',
          ),
          _weatherItem(
            Icons.water_drop,
            '${w.humidity?.toStringAsFixed(0) ?? '--'}%',
            'HUMIDITY',
          ),
          _weatherItem(
            w.isRaining ? Icons.umbrella : Icons.wb_sunny,
            w.isRaining ? 'RAIN' : 'DRY',
            'STATUS',
          ),
          _weatherItem(
            Icons.air,
            '${w.windSpeed?.toStringAsFixed(1) ?? '--'} m/s',
            'WIND',
          ),
        ],
      ),
    );
  }

  Widget _weatherItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            fontSize: 9,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildPositionsList(
    List<PositionModel> positions,
    List<DriverModel> drivers,
    SessionModel session,
  ) {
    if (positions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: session.isLive
            ? Row(
                children: [
                  const Icon(Icons.sensors, color: AppColors.f1Red, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '🔴 Session is live! Timing data is being collected — pull down to refresh or check back in a moment.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                'Positions and other data will be available after session.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
      );
    }

    final driverMap = {for (final d in drivers) d.driverNumber: d};
    final bool showPodium =
        session.isCompleted &&
        (session.sessionName.toLowerCase().contains('race') ||
            session.sessionName.toLowerCase().contains('sprint')) &&
        positions.length >= 3;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (showPodium) ...[
            Builder(
              builder: (context) {
                final top3 = positions.take(3).toList();
                final podiumDrivers = top3.map((p) {
                  final driver = driverMap[p.driverNumber];
                  final teamColor =
                      _parseColor(driver?.teamColour) ??
                      AppColors.textSecondary;
                  return PodiumDriver(
                    firstName: driver?.firstName ?? '',
                    lastName: driver?.lastName ?? '',
                    teamColor: teamColor,
                    pointsOrTime: p.position.toString(),
                    pointsLabel: 'POS',
                    flagEmoji: AppUtils.getFlagEmoji(driver?.countryCode ?? ''),
                    position: p.position,
                  );
                }).toList();
                return PodiumWidget(drivers: podiumDrivers);
              },
            ),
            const SizedBox(height: 16),
          ],
          ...positions.skip(showPodium ? 3 : 0).take(20).map((p) {
            final driver = driverMap[p.driverNumber];
            final teamColor = _parseColor(driver?.teamColour);
            final posColor = p.position == 1
                ? AppColors.racingGold
                : p.position == 2
                ? AppColors.racingSilver
                : p.position == 3
                ? AppColors.racingBronze
                : AppColors.textSecondary;

            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: teamColor ?? AppColors.divider,
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      'P${p.position}',
                      style: AppTypography.titleMedium.copyWith(
                        color: posColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          teamColor?.withValues(alpha: 0.2) ??
                          AppColors.divider,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${p.driverNumber}',
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      driver?.nameAcronym ?? '#${p.driverNumber}',
                      style: AppTypography.titleMedium,
                    ),
                  ),
                  Text(
                    driver?.teamName ?? '',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRaceControl(List<RaceControlModel> msgs, AppTimezone timezone, SessionModel session) {
    if (msgs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: session.isLive
            ? Row(
                children: [
                  const Icon(Icons.sensors, color: AppColors.f1Red, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '🔴 Session is live! Race control messages will appear here as the session progresses.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              )
            : Text(
                'No race control messages.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: msgs.take(50).map((m) {
          final flagColor = _flagColor(m.flag);
          final timeStr = m.date != null
              ? '${formatDateTimeInZone(m.date!, timezone, 'HH:mm:ss')} ${timezone.displayName}'
              : '';
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(8),
              border: Border(left: BorderSide(color: flagColor, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      color: flagColor.withValues(alpha: 0.2),
                      child: Text(
                        m.flag.isNotEmpty ? m.flag : m.category.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(
                          color: flagColor,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    if (m.lapNumber != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        'LAP ${m.lapNumber}',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      timeStr,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  m.message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTyreStints(List<StintModel> stints, List<DriverModel> drivers) {
    if (stints.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No tyre stint data available.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final driverMap = {for (final d in drivers) d.driverNumber: d};
    // Group by driver
    final Map<int, List<StintModel>> byDriver = {};
    for (final s in stints) {
      byDriver.putIfAbsent(s.driverNumber, () => []).add(s);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: byDriver.entries.take(10).map((entry) {
          final driver = driverMap[entry.key];
          final driverStints = entry.value
            ..sort((a, b) => a.stintNumber.compareTo(b.stintNumber));
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver?.nameAcronym ?? '#${entry.key}',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: driverStints.map((s) {
                    final compColor = _compoundColor(s.compound);
                    return Expanded(
                      flex: (s.lapsOnTyre > 0 ? s.lapsOnTyre : 1),
                      child: Container(
                        margin: const EdgeInsets.only(right: 2),
                        height: 20,
                        decoration: BoxDecoration(
                          color: compColor.withValues(alpha: 0.3),
                          border: Border.all(color: compColor),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          s.compound.substring(0, 1),
                          style: AppTypography.labelSmall.copyWith(
                            color: compColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 4),
                Row(
                  children: driverStints
                      .map(
                        (s) => Expanded(
                          flex: (s.lapsOnTyre > 0 ? s.lapsOnTyre : 1),
                          child: Text(
                            '${s.lapsOnTyre}L',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 9,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPitStops(List<PitModel> pits, List<DriverModel> drivers) {
    if (pits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No pit stop data available.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final driverMap = {for (final d in drivers) d.driverNumber: d};

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text(
                    'DRIVER',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    'LAP',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'DURATION',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                Text(
                  'TIME (IST)',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          ...pits.map((p) {
            final driver = driverMap[p.driverNumber];
            final timeStr = p.date != null
                ? DateFormat('HH:mm:ss').format(p.date!)
                : '—';
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      driver?.nameAcronym ?? '#${p.driverNumber}',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: Text(
                      'L${p.lapNumber}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      p.formattedDuration,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.racingGold,
                      ),
                    ),
                  ),
                  Text(
                    timeStr,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color? _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    try {
      return Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return null;
    }
  }

  Color _flagColor(String flag) {
    switch (flag.toUpperCase()) {
      case 'GREEN':
        return const Color(0xFF27C93F);
      case 'YELLOW':
        return AppColors.racingGold;
      case 'RED':
        return AppColors.f1Red;
      case 'CHEQUERED':
        return AppColors.textPrimary;
      case 'SC':
        return AppColors.safetyCarYellow;
      case 'VSC':
        return AppColors.racingGold;
      case 'BLUE':
        return Colors.blue;
      case 'BLACK AND WHITE':
        return AppColors.textSecondary;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _compoundColor(String compound) {
    switch (compound.toUpperCase()) {
      case 'SOFT':
        return const Color(0xFFE8002D);
      case 'MEDIUM':
        return const Color(0xFFFFC906);
      case 'HARD':
        return const Color(0xFFFFFFFF);
      case 'INTERMEDIATE':
        return const Color(0xFF39B54A);
      case 'WET':
        return const Color(0xFF0067FF);
      default:
        return AppColors.textSecondary;
    }
  }
}

class PitwallCountdownBanner extends ConsumerStatefulWidget {
  const PitwallCountdownBanner({super.key});

  @override
  ConsumerState<PitwallCountdownBanner> createState() =>
      _PitwallCountdownBannerState();
}

class _PitwallCountdownBannerState
    extends ConsumerState<PitwallCountdownBanner> {
  late Timer _timer;
  DateTime _now = getAppNow();

  @override
  void initState() {
    super.initState();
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
    final timezone = ref.watch(timezoneProvider);

    return nextRaceSessionAsync.when(
      data: (session) {
        if (session == null) return const SizedBox.shrink();

        Duration countdown = Duration.zero;
        if (session.dateStart != null) {
          final diff = session.dateStart!.difference(_now);
          countdown = diff.isNegative ? Duration.zero : diff;
        }

        final d = countdown.inDays;
        final h = countdown.inHours.remainder(24).toString().padLeft(2, '0');
        final m = countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
        final s = countdown.inSeconds.remainder(60).toString().padLeft(2, '0');

        final raceDateStr = session.dateStart != null
            ? '${formatDateTimeInZone(session.dateStart!, timezone, 'EEE d MMM · HH:mm')} ${timezone.displayName}'
            : '—';

        final meetingName =
            nextMeetingAsync.asData?.value?.meetingName ?? session.countryName;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF250808), Color(0xFF140808), Color(0xFF0F0F0F)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.f1Red.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.f1Red.withOpacity(0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.f1Red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'NEXT LIVE ACTION',
                      style: AppTypography.liveLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      session.sessionName.toUpperCase(),
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sensors, color: AppColors.f1Red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚡ LIVE TELEMETRY ALERT: Real-time positions, telemetry & timing will stream live on this page starting $raceDateStr ($meetingName)!',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _countdownUnit(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.countdownNumber.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.labelSmall.copyWith(fontSize: 9)),
      ],
    );
  }

  Widget _countdownSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: AppTypography.countdownNumber.copyWith(
          color: AppColors.f1Red,
          fontSize: 20,
          height: 1.1,
        ),
      ),
    );
  }
}
