/// Lap data for a driver. Endpoint: GET /laps
class LapModel {
  final int meetingKey;
  final int sessionKey;
  final int driverNumber;
  final int lapNumber;
  final double? lapDuration;      // seconds
  final bool isPitOutLap;
  final double? durationSector1; // seconds
  final double? durationSector2;
  final double? durationSector3;
  final int? i1Speed;             // km/h
  final int? i2Speed;
  final int? stSpeed;             // speed trap
  final bool? segmentsValid;

  LapModel({
    required this.meetingKey,
    required this.sessionKey,
    required this.driverNumber,
    required this.lapNumber,
    this.lapDuration,
    required this.isPitOutLap,
    this.durationSector1,
    this.durationSector2,
    this.durationSector3,
    this.i1Speed,
    this.i2Speed,
    this.stSpeed,
    this.segmentsValid,
  });

  /// Human-readable lap time e.g. "1:23.456"
  String get formattedLapTime {
    if (lapDuration == null) return '--:--';
    final total = lapDuration!;
    final mins = (total ~/ 60);
    final secs = total % 60;
    return '${mins.toString()}:${secs.toStringAsFixed(3).padLeft(6, '0')}';
  }

  factory LapModel.fromJson(Map<String, dynamic> json) {
    return LapModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      driverNumber: json['driver_number'] as int? ?? 0,
      lapNumber: json['lap_number'] as int? ?? 0,
      lapDuration: (json['lap_duration'] as num?)?.toDouble(),
      isPitOutLap: json['is_pit_out_lap'] as bool? ?? false,
      durationSector1: (json['duration_sector_1'] as num?)?.toDouble(),
      durationSector2: (json['duration_sector_2'] as num?)?.toDouble(),
      durationSector3: (json['duration_sector_3'] as num?)?.toDouble(),
      i1Speed: json['i1_speed'] as int?,
      i2Speed: json['i2_speed'] as int?,
      stSpeed: json['st_speed'] as int?,
    );
  }
}
