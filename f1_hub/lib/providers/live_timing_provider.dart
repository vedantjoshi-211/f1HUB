import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/position_model.dart';
import '../data/models/weather_model.dart';
import '../data/models/race_control_model.dart';
import '../data/models/stint_model.dart';
import '../data/models/pit_model.dart';
import '../data/models/interval_model.dart';
import '../data/repositories/live_timing_repository.dart';
import 'session_provider.dart';

// ---------------------------------------------------------------------------
// Helper: returns the right polling interval based on session status
// ---------------------------------------------------------------------------
Duration _pollInterval(bool isLive) =>
    isLive ? const Duration(seconds: 5) : const Duration(seconds: 30);

// ---------------------------------------------------------------------------
// Live Positions — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final livePositionsProvider =
    StreamProvider.family<List<PositionModel>, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getLatestPositions(sessionKey);
    } catch (_) {
      // silently skip on error, will retry next interval
    }
    await Future.delayed(_pollInterval(isLive));
  }
});

// ---------------------------------------------------------------------------
// Weather — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final sessionWeatherProvider =
    StreamProvider.family<WeatherModel?, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getLatestWeather(sessionKey);
    } catch (_) {}
    await Future.delayed(_pollInterval(isLive));
  }
});

// ---------------------------------------------------------------------------
// Race Control — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final raceControlProvider =
    StreamProvider.family<List<RaceControlModel>, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getRaceControl(sessionKey);
    } catch (_) {}
    await Future.delayed(_pollInterval(isLive));
  }
});

// ---------------------------------------------------------------------------
// Tyre Stints — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final stintsProvider =
    StreamProvider.family<List<StintModel>, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getStints(sessionKey);
    } catch (_) {}
    await Future.delayed(_pollInterval(isLive));
  }
});

// ---------------------------------------------------------------------------
// Pit Stops — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final pitsProvider =
    StreamProvider.family<List<PitModel>, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getPits(sessionKey);
    } catch (_) {}
    await Future.delayed(_pollInterval(isLive));
  }
});

// ---------------------------------------------------------------------------
// Intervals — auto-refreshes every 5s when live, 30s otherwise
// ---------------------------------------------------------------------------
final intervalsProvider =
    StreamProvider.family<List<IntervalModel>, int>((ref, sessionKey) async* {
  final repo = ref.watch(liveTimingRepositoryProvider);
  final sessionAsync = ref.watch(latestSessionProvider);
  final isLive = sessionAsync.when(
    data: (s) => s?.isLive ?? false,
    loading: () => false,
    error: (_, __) => false,
  );

  while (true) {
    try {
      yield await repo.getIntervals(sessionKey);
    } catch (_) {}
    await Future.delayed(_pollInterval(isLive));
  }
});
