import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/driver_standing_model.dart';
import '../models/constructor_standing_model.dart';
import '../services/ergast_service.dart';

final ergastServiceProvider = Provider((ref) => ErgastService());

final standingsRepositoryProvider = Provider((ref) {
  return StandingsRepository(ref.watch(ergastServiceProvider));
});

class StandingsRepository {
  final ErgastService _service;

  StandingsRepository(this._service);

  Future<List<DriverStandingModel>> getDriverStandings({int? year}) async {
    final raw = await _service.getDriverStandings(year: year);
    return raw.map((j) => DriverStandingModel.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<List<ConstructorStandingModel>> getConstructorStandings({int? year}) async {
    final raw = await _service.getConstructorStandings(year: year);
    return raw.map((j) => ConstructorStandingModel.fromJson(j as Map<String, dynamic>)).toList();
  }
}
