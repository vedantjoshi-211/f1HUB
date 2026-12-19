import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';

class RaceCard extends StatelessWidget {
  final RaceEvent race;
  final VoidCallback? onTap;
  final bool isCompact;

  const RaceCard({
    super.key,
    required this.race,
    this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) return _buildCompactCard();
    return _buildFullCard();
  }

  Widget _buildFullCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: race.isNext
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A0000), Color(0xFF0D0D0D)],
                )
              : AppColors.cardGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: race.isNext
                ? AppColors.f1Red.withOpacity(0.5)
                : AppColors.border,
            width: race.isNext ? 1.5 : 0.5,
          ),
          boxShadow: race.isNext ? AppShadows.redGlow : AppShadows.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: race.isNext
                      ? AppColors.f1Red.withOpacity(0.15)
                      : AppColors.backgroundElevated,
                ),
                child: Row(
                  children: [
                    // Round badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: race.isNext
                            ? AppColors.f1Red
                            : AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(4),
                        border: race.isNext
                            ? null
                            : Border.all(
                                color: AppColors.border, width: 0.5),
                      ),
                      child: Text(
                        'ROUND ${race.round}',
                        style: AppTypography.labelSmall.copyWith(
                          color: race.isNext
                              ? Colors.white
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (race.isNext)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.racingGold,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'NEXT',
                          style: AppTypography.labelSmall
                              .copyWith(color: Colors.black),
                        ),
                      ),
                    if (race.hasSprintRace)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.tealAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: AppColors.tealAccent, width: 0.5),
                        ),
                        child: Text(
                          'SPRINT',
                          style: AppTypography.labelSmall
                              .copyWith(color: AppColors.tealAccent),
                        ),
                      ),
                    const Spacer(),
                    Text(race.flag, style: const TextStyle(fontSize: 20)),
                  ],
                ),
              ),
              // Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(race.name, style: AppTypography.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      race.circuit,
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          '${race.city}, ${race.country}',
                          style: AppTypography.bodySmall,
                        ),
                        const Spacer(),
                        const Icon(Icons.calendar_today,
                            size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          race.dateRange,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    if (race.isCompleted && race.raceWinner != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        height: 1,
                        color: AppColors.divider,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.emoji_events,
                              size: 14, color: AppColors.racingGold),
                          const SizedBox(width: 6),
                          Text(
                            race.raceWinner!,
                            style: AppTypography.titleSmall.copyWith(
                                color: AppColors.racingGold),
                          ),
                          if (race.fastestLap != null) ...[
                            const Spacer(),
                            const Icon(Icons.timer,
                                size: 14, color: AppColors.tealAccent),
                            const SizedBox(width: 4),
                            Text(
                              race.fastestLap!,
                              style: AppTypography.bodySmall
                                  .copyWith(color: AppColors.tealAccent),
                            ),
                          ]
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'R${race.round}',
                  style: AppTypography.labelSmall
                      .copyWith(color: AppColors.textTertiary),
                ),
                Text(race.flag, style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              race.country,
              style: AppTypography.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              race.dateRange,
              style: AppTypography.bodySmall,
            ),
            if (race.isCompleted && race.raceWinner != null) ...[
              const SizedBox(height: 8),
              Text(
                '🏆 ${race.raceWinner}',
                style: AppTypography.bodySmall
                    .copyWith(color: AppColors.racingGold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
