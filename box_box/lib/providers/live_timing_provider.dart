import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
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
// Refresh Trigger — incrementing this causes all stream providers to
// immediately re-poll WITHOUT destroying the stream (so _lastGood is kept
// and the UI never flashes blank during a pull-to-refresh).
// ---------------------------------------------------------------------------
final pitwallRefreshTriggerProvider = StateProvider<int>((ref) => 0);

// ---------------------------------------------------------------------------
// Live Positions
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

  // Watch the refresh trigger — any change restarts the while-loop immediately
  // by triggering a new stream emission cycle, but does NOT destroy the stream.
  // We use a local completer so the trigger acts as an interrupt.
  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);

  List<PositionModel> lastGood = [];
  while (true) {
    try {
      final result = await repo.getLatestPositions(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      // Preserve last good data — never blank out on transient failures
      yield lastGood;
    }

    // Wait for poll interval OR a manual refresh trigger, whichever comes first
    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});

// ---------------------------------------------------------------------------
// Weather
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

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  WeatherModel? lastGood;

  while (true) {
    try {
      final result = await repo.getLatestWeather(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      yield lastGood;
    }

    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});

// ---------------------------------------------------------------------------
// Race Control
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

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  List<RaceControlModel> lastGood = [];

  while (true) {
    try {
      final result = await repo.getRaceControl(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      yield lastGood;
    }

    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});

// ---------------------------------------------------------------------------
// Tyre Stints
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

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  List<StintModel> lastGood = [];

  while (true) {
    try {
      final result = await repo.getStints(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      yield lastGood;
    }

    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});

// ---------------------------------------------------------------------------
// Pit Stops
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

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  List<PitModel> lastGood = [];

  while (true) {
    try {
      final result = await repo.getPits(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      yield lastGood;
    }

    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});

// ---------------------------------------------------------------------------
// Intervals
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

  var lastTrigger = ref.read(pitwallRefreshTriggerProvider);
  List<IntervalModel> lastGood = [];

  while (true) {
    try {
      final result = await repo.getIntervals(sessionKey);
      lastGood = result;
      yield result;
    } catch (_) {
      yield lastGood;
    }

    final triggerCompleter = Completer<void>();
    final subscription = ref.container
        .listen(pitwallRefreshTriggerProvider, (_, next) {
      if (next != lastTrigger && !triggerCompleter.isCompleted) {
        lastTrigger = next;
        triggerCompleter.complete();
      }
    });
    await Future.any([
      Future.delayed(_pollInterval(isLive)),
      triggerCompleter.future,
    ]);
    subscription.close();
  }
});
