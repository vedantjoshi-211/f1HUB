import '../../core/utils/time_utils.dart';

/// Represents a session within an F1 meeting weekend.
/// Endpoint: GET /sessions
class SessionModel {
  final int sessionKey;
  final int meetingKey;
  final String sessionName;  // e.g. "Race", "Qualifying", "Sprint", "Practice 1"
  final String sessionType;  // e.g. "Race", "Qualifying", "Practice"
  final DateTime? dateStart; // UTC
  final DateTime? dateEnd;   // UTC
  final String location;
  final String countryName;
  final String countryCode;
  final String circuitShortName;
  final int year;

  SessionModel({
    required this.sessionKey,
    required this.meetingKey,
    required this.sessionName,
    required this.sessionType,
    this.dateStart,
    this.dateEnd,
    required this.location,
    required this.countryName,
    required this.countryCode,
    required this.circuitShortName,
    required this.year,
  });

  /// True if this session is currently live
  bool get isLive {
    final now = getAppNow();
    if (dateStart == null || dateEnd == null) return false;
    return now.isAfter(dateStart!) && now.isBefore(dateEnd!);
  }

  /// True if this session has already ended
  bool get isCompleted {
    if (dateEnd == null) return false;
    return getAppNow().isAfter(dateEnd!);
  }

  /// True if this session hasn't started yet
  bool get isUpcoming {
    if (dateStart == null) return false;
    return getAppNow().isBefore(dateStart!);
  }

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      sessionKey: json['session_key'] as int? ?? 0,
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionName: json['session_name'] as String? ?? '',
      sessionType: json['session_type'] as String? ?? '',
      dateStart: parseToUtc(json['date_start'] as String?),
      dateEnd: parseToUtc(json['date_end'] as String?),
      location: json['location'] as String? ?? '',
      countryName: json['country_name'] as String? ?? '',
      countryCode: json['country_code'] as String? ?? '',
      circuitShortName: json['circuit_short_name'] as String? ?? '',
      year: json['year'] as int? ?? getAppNow().year,
    );
  }
}
