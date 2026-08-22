import '../../core/utils/time_utils.dart';

/// Represents an F1 meeting (Grand Prix weekend) from the OpenF1 API.
/// Endpoint: GET /meetings
class MeetingModel {
  final int meetingKey;
  final String meetingName;
  final String meetingOfficialName;
  final String location;
  final String countryName;
  final String countryCode;
  final String circuitShortName;
  final DateTime? dateStart; // UTC
  final DateTime? dateEnd; // UTC
  final int year;

  MeetingModel({
    required this.meetingKey,
    required this.meetingName,
    required this.meetingOfficialName,
    required this.location,
    required this.countryName,
    required this.countryCode,
    required this.circuitShortName,
    this.dateStart,
    this.dateEnd,
    required this.year,
  });

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    return MeetingModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      meetingName: json['meeting_name'] as String? ?? '',
      meetingOfficialName: json['meeting_official_name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      countryName: json['country_name'] as String? ?? '',
      countryCode: json['country_code'] as String? ?? '',
      circuitShortName: json['circuit_short_name'] as String? ?? '',
      dateStart: parseToUtc(json['date_start'] as String?),
      dateEnd: parseToUtc(json['date_end'] as String?),
      year: json['year'] as int? ?? getAppNow().year,
    );
  }
}
