import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_utils.dart';

class PodiumDriver {
  final String firstName;
  final String lastName;
  final Color teamColor;
  final String pointsOrTime;
  final String pointsLabel;
  final String flagEmoji;
  final int position;

  PodiumDriver({
    required this.firstName,
    required this.lastName,
    required this.teamColor,
    required this.pointsOrTime,
    required this.pointsLabel,
    required this.flagEmoji,
    required this.position,
  });
}

class PodiumWidget extends StatelessWidget {
  final List<PodiumDriver> drivers;

  const PodiumWidget({super.key, required this.drivers});

  @override
  Widget build(BuildContext context) {
    if (drivers.isEmpty) return const SizedBox.shrink();

    // Map by position
    final p1 = drivers.firstWhere((d) => d.position == 1, orElse: () => drivers[0]);
    final p2 = drivers.firstWhere((d) => d.position == 2, orElse: () => drivers.length > 1 ? drivers[1] : p1);
    final p3 = drivers.firstWhere((d) => d.position == 3, orElse: () => drivers.length > 2 ? drivers[2] : p1);

    return Container(
      height: 250,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (drivers.length > 1) Expanded(flex: 3, child: _buildPodiumStep(p2, 200, false)),
          if (drivers.length > 1) const SizedBox(width: 8),
          Expanded(flex: 4, child: _buildPodiumStep(p1, 240, true)),
          if (drivers.length > 2) const SizedBox(width: 8),
          if (drivers.length > 2) Expanded(flex: 3, child: _buildPodiumStep(p3, 190, false)),
        ],
      ),
    );
  }

  Widget _buildPodiumStep(PodiumDriver driver, double height, bool isCenter) {
    final imageUrl = AppUtils.getDriverImageUrl(driver.firstName, driver.lastName);
    
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Background Box
          Container(
            height: height * 0.85,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  driver.teamColor.withValues(alpha: 0.8),
                  AppColors.backgroundCard,
                ],
                stops: const [0.0, 0.7],
              ),
              border: Border(
                top: BorderSide(color: driver.teamColor, width: 2),
                left: BorderSide(color: driver.teamColor, width: 2),
                right: BorderSide(color: driver.teamColor, width: 2),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Huge Number Watermark
                Positioned(
                  top: -15,
                  left: driver.position == 2 ? -15 : null,
                  right: driver.position != 2 ? -15 : null,
                  child: Text(
                    '${driver.position}',
                    style: AppTypography.displayLarge.copyWith(
                      fontSize: 130,
                      color: Colors.white.withValues(alpha: 0.15),
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Driver Photo
          Positioned(
            bottom: 35, // Right above the name bar
            left: 0, // No horizontal bleed to keep images clean
            right: 0,
            child: Image.network(
              imageUrl,
              height: height * 0.75, // Scale to fit nicely
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stackTrace) => const SizedBox(),
            ),
          ),

          // Points / Data Box
          Positioned(
            top: (height * 0.15) + 6,
            left: driver.position == 2 ? null : 6,
            right: driver.position == 2 ? 6 : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Text(
                    driver.pointsOrTime,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      height: 1.0,
                    ),
                  ),
                  if (driver.pointsLabel.toUpperCase() != 'POS') ...[
                    const SizedBox(height: 2),
                    Text(
                      driver.pointsLabel,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 8,
                        height: 1.0,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Name and Flag Bar
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 35,
              width: double.infinity,
              decoration: BoxDecoration(
                color: driver.teamColor,
                border: Border.all(color: driver.teamColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    driver.flagEmoji,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      driver.lastName.toUpperCase(),
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
