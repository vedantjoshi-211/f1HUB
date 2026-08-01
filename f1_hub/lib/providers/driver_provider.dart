import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/driver_model.dart';
import '../data/repositories/driver_repository.dart';

final latestDriversProvider = FutureProvider<List<DriverModel>>((ref) async {
  final repository = ref.watch(driverRepositoryProvider);
  return repository.getDrivers();
});
