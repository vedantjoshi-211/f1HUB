import '../../core/utils/time_utils.dart';

/// Weather at the circuit. Endpoint: GET /weather
class WeatherModel {
  final int meetingKey;
  final int sessionKey;
  final double? airTemperature;    // °C
  final double? trackTemperature;  // °C
  final double? humidity;          // %
  final double? pressure;          // mbar
  final double? rainfall;          // mm
  final double? windSpeed;         // m/s
  final int? windDirection;        // degrees
  final DateTime? date;            // IST

  WeatherModel({
    required this.meetingKey,
    required this.sessionKey,
    this.airTemperature,
    this.trackTemperature,
    this.humidity,
    this.pressure,
    this.rainfall,
    this.windSpeed,
    this.windDirection,
    this.date,
  });

  bool get isRaining => (rainfall ?? 0) > 0;

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      meetingKey: json['meeting_key'] as int? ?? 0,
      sessionKey: json['session_key'] as int? ?? 0,
      airTemperature: (json['air_temperature'] as num?)?.toDouble(),
      trackTemperature: (json['track_temperature'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
      pressure: (json['pressure'] as num?)?.toDouble(),
      rainfall: (json['rainfall'] as num?)?.toDouble(),
      windSpeed: (json['wind_speed'] as num?)?.toDouble(),
      windDirection: json['wind_direction'] as int?,
      date: parseToUtc(json['date'] as String?),
    );
  }
}
