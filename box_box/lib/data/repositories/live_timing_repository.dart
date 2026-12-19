import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/openf1_service.dart';
import '../models/position_model.dart';
import '../models/lap_model.dart';
import '../models/weather_model.dart';
import '../models/race_control_model.dart';
import '../models/stint_model.dart';
import '../models/pit_model.dart';
import '../models/interval_model.dart';

final liveTimingRepositoryProvider = Provider<LiveTimingRepository>((ref) {
  return LiveTimingRepository(ref.watch(openF1ServiceProvider));
});

/// Repository for all real-time/session telemetry data.
class LiveTimingRepository {
  final OpenF1Service _service;
  LiveTimingRepository(this._service);

  /// Latest position for every driver in the session.
  /// Returns the most recent position entry per driver.
  Future<List<PositionModel>> getLatestPositions(int sessionKey) async {
    final raw = await _service.getPositions(
      queryParameters: {'session_key': sessionKey},
    );
    if (raw.isEmpty) return [];
    final all = raw
        .map((j) => PositionModel.fromJson(j as Map<String, dynamic>))
        .toList();

    // Collapse to latest per driver
    final Map<int, PositionModel> latestByDriver = {};
    for (final p in all) {
      final existing = latestByDriver[p.driverNumber];
      if (existing == null || (p.date?.isAfter(existing.date ?? DateTime(0)) ?? false)) {
        latestByDriver[p.driverNumber] = p;
      }
    }
    final positions = latestByDriver.values.toList();
    positions.sort((a, b) => a.position.compareTo(b.position));
    return positions;
  }

  /// Get lap times for a driver.
  Future<List<LapModel>> getLaps(int sessionKey, int driverNumber) async {
    final raw = await _service.getLaps(queryParameters: {
      'session_key': sessionKey,
      'driver_number': driverNumber,
    });
    return raw.map((j) => LapModel.fromJson(j as Map<String, dynamic>)).toList();
  }

  /// Get the fastest lap in the session (across all drivers).
  Future<LapModel?> getFastestLap(int sessionKey) async {
    final raw = await _service.getLaps(
      queryParameters: {'session_key': sessionKey},
    );
    final laps = raw
        .map((j) => LapModel.fromJson(j as Map<String, dynamic>))
        .where((l) => l.lapDuration != null && !l.isPitOutLap)
        .toList();
    if (laps.isEmpty) return null;
    laps.sort((a, b) => a.lapDuration!.compareTo(b.lapDuration!));
    return laps.first;
  }

  /// Latest weather snapshot.
  Future<WeatherModel?> getLatestWeather(int sessionKey) async {
    final raw = await _service.getWeather(
      queryParameters: {'session_key': sessionKey},
    );
    if (raw.isEmpty) return null;
    final all = raw.map((j) => WeatherModel.fromJson(j as Map<String, dynamic>)).toList();
    all.sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    return all.first;
  }

  /// All race control messages for the session, newest first.
  Future<List<RaceControlModel>> getRaceControl(int sessionKey) async {
    final raw = await _service.getRaceControl(
      queryParameters: {'session_key': sessionKey},
    );
    if (raw.isEmpty) return [];
    final msgs = raw
        .map((j) => RaceControlModel.fromJson(j as Map<String, dynamic>))
        .toList();
    msgs.sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    return msgs.take(50).toList();
  }

  /// Tyre stints for all drivers in the session.
  Future<List<StintModel>> getStints(int sessionKey) async {
    final raw = await _service.getStints(
      queryParameters: {'session_key': sessionKey},
    );
    if (raw.isEmpty) return [];
    return raw.map((j) => StintModel.fromJson(j as Map<String, dynamic>)).toList();
  }

  /// All pit stops in the session.
  Future<List<PitModel>> getPits(int sessionKey) async {
    final raw = await _service.getPits(
      queryParameters: {'session_key': sessionKey},
    );
    final pits = raw.map((j) => PitModel.fromJson(j as Map<String, dynamic>)).toList();
    pits.sort((a, b) => a.lapNumber.compareTo(b.lapNumber));
    return pits;
  }

  /// Latest intervals for all drivers.
  Future<List<IntervalModel>> getIntervals(int sessionKey) async {
    final raw = await _service.getIntervals(
      queryParameters: {'session_key': sessionKey},
    );
    if (raw.isEmpty) return [];
    final all = raw
        .map((j) => IntervalModel.fromJson(j as Map<String, dynamic>))
        .toList();

    // Get latest per driver
    final Map<int, IntervalModel> latest = {};
    for (final i in all) {
      final ex = latest[i.driverNumber];
      if (ex == null || (i.date?.isAfter(ex.date ?? DateTime(0)) ?? false)) {
        latest[i.driverNumber] = i;
      }
    }
    return latest.values.toList();
  }
}
