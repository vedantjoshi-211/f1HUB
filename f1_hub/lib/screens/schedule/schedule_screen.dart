import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';
import '../../widgets/common/f1_app_bar.dart';
import '../../widgets/common/grid_pit_card.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  Widget build(BuildContext context) {
    final races = DummyData.races;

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
                  Text('SEASON ROAD', style: AppTypography.displayMedium.copyWith(fontSize: 32)),
                  const SizedBox(height: 8),
                  Text('2025 · 24 ROUNDS · 11 COMPLETE', style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, letterSpacing: 1.5)),
                ],
              ),
            ),
            
            const SizedBox(height: 8),

            // Timeline List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                itemCount: races.length,
                itemBuilder: (context, index) {
                  return _buildTimelineItem(races[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(RaceEvent race) {
    final bool isCompleted = race.isCompleted;
    final bool isActive = race.isNext;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Column (Timeline)
          SizedBox(
            width: 36,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // Vertical line
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 17,
                  child: Container(
                    width: 1,
                    color: AppColors.divider,
                  ),
                ),
                // Indicator Box
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.f1Red : AppColors.backgroundCard,
                      border: Border.all(
                        color: isActive ? AppColors.f1Red : AppColors.divider,
                        width: 1,
                      ),
                      boxShadow: isActive ? [BoxShadow(color: AppColors.f1Red.withOpacity(0.5), blurRadius: 10, spreadRadius: 1)] : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      race.round.toString().padLeft(2, '0'),
                      style: AppTypography.labelLarge.copyWith(
                        color: isActive ? Colors.white : (isCompleted ? AppColors.textSecondary : Colors.white),
                        fontFamily: 'monospace', // Or fallback to default sans
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right Column (Card)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 8),
              child: GridPitCard(
                isActive: isActive,
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          border: const Border(bottom: BorderSide(color: AppColors.f1Red, width: 0.5)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('RACE WEEK', style: AppTypography.labelMedium.copyWith(color: AppColors.f1Red, letterSpacing: 2.0)),
                            const Icon(Icons.circle, color: AppColors.f1Red, size: 8),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(race.country.toUpperCase(), style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary, letterSpacing: 2.0)),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(race.city.toUpperCase(), style: AppTypography.displayMedium.copyWith(fontSize: 28))),
                              if (isCompleted && race.raceWinner != null)
                                Text(
                                  race.raceWinner!.split(' ').last.substring(0, 3).toUpperCase(),
                                  style: AppTypography.titleLarge.copyWith(color: AppColors.f1Red), // Mock color for winner
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (isActive)
                            Text('LIGHTS OUT IN 2D · 14H', style: AppTypography.headlineSmall.copyWith(color: AppColors.f1Red))
                          else if (isCompleted)
                            Row(
                              children: [
                                _buildPodiumDot(AppColors.racingGold),
                                _buildPodiumDot(AppColors.racingSilver),
                                _buildPodiumDot(AppColors.racingBronze),
                              ],
                            )
                          else
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('UPCOMING', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                                Text('9D', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary)), // Mock countdown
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
        ],
      ),
    );
  }

  Widget _buildPodiumDot(Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
