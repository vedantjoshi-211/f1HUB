import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/standings_repository.dart';
import '../data/models/driver_standing_model.dart';
import '../data/models/constructor_standing_model.dart';
import '../core/utils/time_utils.dart';

/// Provider for current year's driver standings (auto-refreshes every 5 mins)
final driverStandingsProvider = FutureProvider<List<DriverStandingModel>>((ref) async {
  // Auto-refresh every 5 minutes to ensure live data is fetched automatically
  final timer = Timer(const Duration(minutes: 5), () {
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);

  final repo = ref.watch(standingsRepositoryProvider);
  final year = getAppNow().year;
  
  try {
    // Try current year first
    final standings = await repo.getDriverStandings(year: year);
    if (standings.isNotEmpty) return standings;
    
    // Fallback to previous year if current year hasn't started/no data yet
    return repo.getDriverStandings(year: year - 1);
  } catch (e) {
    // Fallback to previous year on error as well (e.g. 404 for current year)
    return repo.getDriverStandings(year: year - 1);
  }
});

/// Provider for current year's constructor standings (auto-refreshes every 5 mins)
final constructorStandingsProvider = FutureProvider<List<ConstructorStandingModel>>((ref) async {
  // Auto-refresh every 5 minutes
  final timer = Timer(const Duration(minutes: 5), () {
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);

  final repo = ref.watch(standingsRepositoryProvider);
  final year = getAppNow().year;
  
  try {
    final standings = await repo.getConstructorStandings(year: year);
    if (standings.isNotEmpty) return standings;
    
    return repo.getConstructorStandings(year: year - 1);
  } catch (e) {
    return repo.getConstructorStandings(year: year - 1);
  }
});
