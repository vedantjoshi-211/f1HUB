/// Tyre stint for a driver. Endpoint: GET /stints
class StintModel {
  final int meetingKey;
  final int sessionKey;
  final int driverNumber;
  final int stintNumber;
  final String compound;     // "SOFT", "MEDIUM", "HARD", "INTER", "WET"
  final int? lapStart;
  final int? lapEnd;

  StintModel({
    required this.meetingKey,
    required this.sessionKey,
    required this.driverNumber,
    required this.stintNumber,
    required this.compound,
    this.lapStart,
    this.lapEnd,
  });

  int get lapsOnTyre => (lapEnd ?? 0) - (lapStart ?? 0);

  factory StintModel.fromJson(Map<String, dynamic> json) {
    return StintModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      driverNumber: json['driver_number'] as int? ?? 0,
      stintNumber: json['stint_number'] as int? ?? 0,
      compound: json['compound'] as String? ?? 'UNKNOWN',
      lapStart: json['lap_start'] as int?,
      lapEnd: json['lap_end'] as int?,
    );
  }
}
