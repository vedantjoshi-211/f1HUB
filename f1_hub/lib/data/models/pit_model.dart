import '../../core/utils/time_utils.dart';

/// A pit stop record for a driver. Endpoint: GET /pit
class PitModel {
  final int meetingKey;
  final int sessionKey;
  final int driverNumber;
  final int lapNumber;
  final double? pitDuration; // seconds
  final DateTime? date;      // IST

  PitModel({
    required this.meetingKey,
    required this.sessionKey,
    required this.driverNumber,
    required this.lapNumber,
    this.pitDuration,
    this.date,
  });

  String get formattedDuration {
    if (pitDuration == null) return '--';
    return '${pitDuration!.toStringAsFixed(1)}s';
  }

  factory PitModel.fromJson(Map<String, dynamic> json) {
    return PitModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      driverNumber: json['driver_number'] as int? ?? 0,
      lapNumber: json['lap_number'] as int? ?? 0,
      pitDuration: (json['pit_duration'] as num?)?.toDouble(),
      date: parseToUtc(json['date'] as String?),
    );
  }
}
