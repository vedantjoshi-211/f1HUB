import '../../core/utils/time_utils.dart';

/// Gap to leader and interval. Endpoint: GET /intervals
class IntervalModel {
  final int meetingKey;
  final int sessionKey;
  final int driverNumber;
  final DateTime? date;       // IST
  final double? gapToLeader;  // seconds (null if is leader)
  final double? interval;     // gap to driver ahead (seconds)

  IntervalModel({
    required this.meetingKey,
    required this.sessionKey,
    required this.driverNumber,
    this.date,
    this.gapToLeader,
    this.interval,
  });

  String get formattedGap {
    if (gapToLeader == null) return 'LEADER';
    return '+${gapToLeader!.toStringAsFixed(3)}s';
  }

  String get formattedInterval {
    if (interval == null) return '--';
    return '+${interval!.toStringAsFixed(3)}s';
  }

  factory IntervalModel.fromJson(Map<String, dynamic> json) {
    return IntervalModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      driverNumber: json['driver_number'] as int? ?? 0,
      date: parseToUtc(json['date'] as String?),
      gapToLeader: (json['gap_to_leader'] as num?)?.toDouble(),
      interval: (json['interval'] as num?)?.toDouble(),
    );
  }
}
