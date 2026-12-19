import '../../core/utils/time_utils.dart';

/// Race control message (flags, SC, VSC, penalties).
/// Endpoint: GET /race_control
class RaceControlModel {
  final int meetingKey;
  final int sessionKey;
  final DateTime? date;       // IST
  final int? driverNumber;
  final int? lapNumber;
  final String category;     // "Flag", "SafetyCar", "Drs", "Other"
  final String flag;         // "GREEN", "YELLOW", "RED", "CHEQUERED", "CLEAR", "SC", "VSC"
  final String scope;        // "Track", "Sector", "Driver"
  final int? sector;
  final String message;

  RaceControlModel({
    required this.meetingKey,
    required this.sessionKey,
    this.date,
    this.driverNumber,
    this.lapNumber,
    required this.category,
    required this.flag,
    required this.scope,
    this.sector,
    required this.message,
  });

  factory RaceControlModel.fromJson(Map<String, dynamic> json) {
    return RaceControlModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      date: parseToUtc(json['date'] as String?),
      driverNumber: json['driver_number'] as int?,
      lapNumber: json['lap_number'] as int?,
      category: json['category'] as String? ?? '',
      flag: json['flag'] as String? ?? '',
      scope: json['scope'] as String? ?? '',
      sector: json['sector'] as int?,
      message: json['message'] as String? ?? '',
    );
  }
}
