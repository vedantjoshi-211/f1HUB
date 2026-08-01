import '../../core/utils/time_utils.dart';

/// Live race position. Endpoint: GET /position
class PositionModel {
  final int meetingKey;
  final int sessionKey;
  final int driverNumber;
  final int position;
  final DateTime? date; // IST

  PositionModel({
    required this.meetingKey,
    required this.sessionKey,
    required this.driverNumber,
    required this.position,
    this.date,
  });

  factory PositionModel.fromJson(Map<String, dynamic> json) {
    return PositionModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      driverNumber: json['driver_number'] as int? ?? 0,
      position: json['position'] as int? ?? 0,
      date: parseToUtc(json['date'] as String?),
    );
  }
}
