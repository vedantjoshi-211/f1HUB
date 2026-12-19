import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/openf1_service.dart';
import '../models/driver_model.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  final openF1Service = ref.watch(openF1ServiceProvider);
  return DriverRepository(openF1Service);
});

class DriverRepository {
  final OpenF1Service _openF1Service;

  DriverRepository(this._openF1Service);

  /// Fetch drivers for a specific session or generally.
  /// Note: The OpenF1 API typically requires a session_key to return drivers. 
  /// 'latest' can be used to get drivers for the most recent session.
  Future<List<DriverModel>> getDrivers({int? sessionKey}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (sessionKey != null) {
        queryParams['session_key'] = sessionKey;
      } else {
        // Default to latest session to ensure we get data
        queryParams['session_key'] = 'latest'; 
      }

      final rawData = await _openF1Service.getDrivers(queryParameters: queryParams);
      
      return rawData
          .map((json) => DriverModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('DriverRepository Error: $e');
    }
  }
}
