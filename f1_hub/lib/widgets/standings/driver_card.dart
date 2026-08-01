import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';

class DriverCard extends StatelessWidget {
  final Driver driver;
  final int position;
  final VoidCallback? onTap;
  final bool isCompact;

  const DriverCard({
    super.key,
    required this.driver,
    required this.position,
    this.onTap,
    this.isCompact = false,
  });

  Color get _positionColor {
    if (position == 1) return AppColors.racingGold;
    if (position == 2) return AppColors.racingSilver;
    if (position == 3) return AppColors.racingBronze;
    return AppColors.textTertiary;
  }

  Color get _teamColor {
    final hex = driver.teamColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Row(
            children: [
              // Team color strip
              Container(
                width: 4,
                height: isCompact ? 56 : 72,
                color: _teamColor,
              ),
              // Position
              SizedBox(
                width: 52,
                child: Center(
                  child: Text(
                    '$position',
                    style: AppTypography.position.copyWith(
                      color: _positionColor,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
              // Driver info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Text(
                            driver.flag,
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            driver.name,
                            style: AppTypography.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        driver.team,
                        style: AppTypography.bodySmall,
                      ),
                      if (!isCompact) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildStat('${driver.wins}', 'WINS'),
                            const SizedBox(width: 16),
                            _buildStat('${driver.poles}', 'POLES'),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Number badge
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _teamColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: _teamColor.withOpacity(0.4), width: 1),
                ),
                child: Text(
                  '#${driver.number}',
                  style: AppTypography.labelMedium.copyWith(color: _teamColor),
                ),
              ),
              // Points
              Container(
                width: 72,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${driver.points}',
                      style: AppTypography.headlineSmall,
                    ),
                    Text('PTS', style: AppTypography.labelSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.titleSmall
              .copyWith(color: AppColors.textPrimary),
        ),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}

class TeamCard extends StatelessWidget {
  final Team team;
  final int position;
  final VoidCallback? onTap;

  const TeamCard({
    super.key,
    required this.team,
    required this.position,
    this.onTap,
  });

  Color get _positionColor {
    if (position == 1) return AppColors.racingGold;
    if (position == 2) return AppColors.racingSilver;
    if (position == 3) return AppColors.racingBronze;
    return AppColors.textTertiary;
  }

  Color get _teamColor {
    final hex = team.teamColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Row(
            children: [
              // Team color strip
              Container(
                width: 4,
                height: 72,
                color: _teamColor,
              ),
              // Position
              SizedBox(
                width: 52,
                child: Center(
                  child: Text(
                    '$position',
                    style: AppTypography.position.copyWith(
                      color: _positionColor,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
              // Team info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 12, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        team.name,
                        style: AppTypography.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${team.driver1} · ${team.driver2}',
                        style: AppTypography.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          _buildStat('${team.wins}', 'WINS'),
                          const SizedBox(width: 16),
                          _buildStat(team.base.split(',').last.trim(), 'BASE'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Points
              Container(
                width: 72,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${team.points}',
                      style: AppTypography.headlineSmall,
                    ),
                    Text('PTS', style: AppTypography.labelSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.titleSmall
              .copyWith(color: AppColors.textPrimary),
        ),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}
