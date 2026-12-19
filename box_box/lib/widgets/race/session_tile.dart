import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';

class SessionTile extends StatelessWidget {
  final Session session;

  const SessionTile({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    late Widget trailingWidget;

    if (session.isLive) {
      statusColor = AppColors.live;
      trailingWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.live,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('LIVE', style: AppTypography.liveLabel),
      );
    } else if (session.isCompleted) {
      statusColor = AppColors.completed;
      trailingWidget = Text('DONE',
          style: AppTypography.labelSmall.copyWith(color: AppColors.completed));
    } else {
      statusColor = AppColors.upcoming;
      trailingWidget = Text(session.time,
          style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary));
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: session.isLive
            ? AppColors.f1Red.withOpacity(0.1)
            : AppColors.backgroundCard,
        border: Border(
          left: BorderSide(
            color: statusColor,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          // Session badge
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              session.shortName,
              textAlign: TextAlign.center,
              style: AppTypography.labelMedium.copyWith(color: statusColor),
            ),
          ),
          const SizedBox(width: 14),
          // Session info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.name, style: AppTypography.titleMedium),
                const SizedBox(height: 2),
                Text(session.day,
                    style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary)),
              ],
            ),
          ),
          // Trailing
          trailingWidget,
        ],
      ),
    );
  }
}
