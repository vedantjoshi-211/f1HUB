import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/position_model.dart';
import '../data/models/weather_model.dart';
import '../data/models/race_control_model.dart';
import '../data/models/stint_model.dart';
import '../data/models/pit_model.dart';
import '../data/models/interval_model.dart';
import '../data/repositories/live_timing_repository.dart';

/// Live positions (sorted P1→P20) for a session
final livePositionsProvider =
    FutureProvider.family<List<PositionModel>, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getLatestPositions(sessionKey);
});

/// Latest weather for a session
final sessionWeatherProvider =
    FutureProvider.family<WeatherModel?, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getLatestWeather(sessionKey);
});

/// Race control messages for a session (most recent first)
final raceControlProvider =
    FutureProvider.family<List<RaceControlModel>, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getRaceControl(sessionKey);
});

/// All tyre stints for a session
final stintsProvider =
    FutureProvider.family<List<StintModel>, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getStints(sessionKey);
});

/// All pit stops for a session
final pitsProvider =
    FutureProvider.family<List<PitModel>, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getPits(sessionKey);
});

/// Intervals for all drivers in a session
final intervalsProvider =
    FutureProvider.family<List<IntervalModel>, int>((ref, sessionKey) async {
  return ref.watch(liveTimingRepositoryProvider).getIntervals(sessionKey);
});
