import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/driver_standing_model.dart';
import '../../data/models/constructor_standing_model.dart';

class DriverCard extends StatelessWidget {
  final DriverStandingModel driver;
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
    final constructorId = driver.constructorId.toLowerCase();
    if (constructorId.contains('red_bull')) return const Color(0xFF3671C6);
    if (constructorId.contains('mclaren')) return const Color(0xFFFF8000);
    if (constructorId.contains('ferrari')) return const Color(0xFFE8002D);
    if (constructorId.contains('mercedes')) return const Color(0xFF27F4D2);
    if (constructorId.contains('aston_martin')) return const Color(0xFF229971);
    if (constructorId.contains('alpine')) return const Color(0xFF0093CC);
    if (constructorId.contains('haas')) return const Color(0xFFB6BABD);
    if (constructorId.contains('williams')) return const Color(0xFF64C4FF);
    if (constructorId.contains('sauber') || constructorId.contains('kick')) return const Color(0xFF52E252);
    if (constructorId.contains('rb') || constructorId.contains('racing_bulls')) return const Color(0xFF6692FF);
    return AppColors.f1Red;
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
                            '${driver.givenName} ${driver.familyName}',
                            style: AppTypography.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        driver.constructorName,
                        style: AppTypography.bodySmall,
                      ),
                      if (!isCompact) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildStat(driver.wins, 'WINS'),
                            const SizedBox(width: 16),
                            _buildStat(driver.nationality, 'NAT'),
                          ],
                        ),
                      ],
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
                      driver.points,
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
  final ConstructorStandingModel team;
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
    final constructorId = team.constructorId.toLowerCase();
    if (constructorId.contains('red_bull')) return const Color(0xFF3671C6);
    if (constructorId.contains('mclaren')) return const Color(0xFFFF8000);
    if (constructorId.contains('ferrari')) return const Color(0xFFE8002D);
    if (constructorId.contains('mercedes')) return const Color(0xFF27F4D2);
    if (constructorId.contains('aston_martin')) return const Color(0xFF229971);
    if (constructorId.contains('alpine')) return const Color(0xFF0093CC);
    if (constructorId.contains('haas')) return const Color(0xFFB6BABD);
    if (constructorId.contains('williams')) return const Color(0xFF64C4FF);
    if (constructorId.contains('sauber') || constructorId.contains('kick')) return const Color(0xFF52E252);
    if (constructorId.contains('rb') || constructorId.contains('racing_bulls')) return const Color(0xFF6692FF);
    return AppColors.f1Red;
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
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStat(team.wins, 'WINS'),
                          const SizedBox(width: 16),
                          _buildStat(team.nationality, 'NAT'),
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
                      team.points,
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
