import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';
import '../../widgets/common/f1_app_bar.dart';
import '../../widgets/race/session_tile.dart';

class RaceWeekendScreen extends StatelessWidget {
  const RaceWeekendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final race = DummyData.nextRace;
    final sessions = DummyData.nextRaceSessions;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: F1AppBar(title: 'Race Weekend'),
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverToBoxAdapter(
            child: _buildHeroHeader(race),
          ),

          // Sessions section
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: _SectionLabel('SESSION SCHEDULE'),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => SessionTile(session: sessions[index]),
              childCount: sessions.length,
            ),
          ),

          // Circuit info
          SliverToBoxAdapter(
            child: _buildCircuitInfo(race),
          ),

          // Lap record
          SliverToBoxAdapter(
            child: _buildLapRecord(race),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeroHeader(RaceEvent race) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0000), Color(0xFF0D0D0D)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.f1Red.withOpacity(0.4), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Stack(
          children: [
            // Large flag
            Positioned(
              right: -10,
              top: -10,
              child: Opacity(
                opacity: 0.06,
                child: Text(race.flag, style: const TextStyle(fontSize: 160)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.f1Red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('UPCOMING · ROUND ${race.round}',
                            style: AppTypography.liveLabel),
                      ),
                      if (race.hasSprintRace) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.tealAccent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: AppColors.tealAccent, width: 0.5),
                          ),
                          child: Text('SPRINT WEEKEND',
                              style: AppTypography.labelSmall
                                  .copyWith(color: AppColors.tealAccent)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(race.flag, style: const TextStyle(fontSize: 32)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(race.name,
                                style: AppTypography.headlineMedium),
                            const SizedBox(height: 4),
                            Text(race.circuit,
                                style: AppTypography.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Info pills
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _infoPill(Icons.location_on, '${race.city}, ${race.country}'),
                      _infoPill(Icons.calendar_today, race.dateRange),
                      _infoPill(Icons.speed, race.circuitLength),
                      _infoPill(Icons.loop, '${race.laps} laps'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCircular),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textTertiary),
          const SizedBox(width: 5),
          Text(text, style: AppTypography.bodySmall),
        ],
      ),
    );
  }

  Widget _buildCircuitInfo(RaceEvent race) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Text('CIRCUIT INFORMATION',
                style: AppTypography.labelLarge
                    .copyWith(color: AppColors.textSecondary)),
          ),
          Container(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _circuitInfoRow('Circuit Length', race.circuitLength),
                const SizedBox(height: 12),
                _circuitInfoRow('Race Distance',
                    '${(double.parse(race.circuitLength.replaceAll(' km', '')) * race.laps).toStringAsFixed(3)} km'),
                const SizedBox(height: 12),
                _circuitInfoRow('Number of Laps', '${race.laps}'),
                const SizedBox(height: 12),
                _circuitInfoRow('Location', '${race.city}, ${race.country}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circuitInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        Text(value,
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildLapRecord(RaceEvent race) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF001A14), Color(0xFF0D0D0D)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
            color: AppColors.tealAccent.withOpacity(0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.timer, size: 16, color: AppColors.tealAccent),
                const SizedBox(width: 8),
                Text('CIRCUIT LAP RECORD',
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.tealAccent)),
              ],
            ),
            const SizedBox(height: 12),
            Text(race.lapRecord,
                style: AppTypography.displayMedium
                    .copyWith(color: AppColors.tealAccent, fontSize: 28)),
            const SizedBox(height: 4),
            Text(race.lapRecordHolder, style: AppTypography.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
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
