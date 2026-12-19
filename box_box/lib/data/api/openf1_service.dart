import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';

final openF1ServiceProvider = Provider<OpenF1Service>((ref) {
  final dio = ref.watch(dioProvider);
  return OpenF1Service(dio);
});

/// Handles all HTTP communication with the OpenF1 API.
/// All timestamps returned from the API are UTC; conversion to IST
/// is handled by the models via time_utils.dart.
class OpenF1Service {
  final Dio _dio;
  OpenF1Service(this._dio);

  // ---------------------------------------------------------------------------
  // Drivers
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getDrivers({Map<String, dynamic>? queryParameters}) =>
      _get('drivers', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Meetings (Grand Prix weekends)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getMeetings({Map<String, dynamic>? queryParameters}) =>
      _get('meetings', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Sessions (FP1, FP2, Qualifying, Race, etc.)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getSessions({Map<String, dynamic>? queryParameters}) =>
      _get('sessions', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Live Positions (race standing order per lap)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getPositions({Map<String, dynamic>? queryParameters}) =>
      _get('position', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Laps (detailed lap timing per driver)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getLaps({Map<String, dynamic>? queryParameters}) =>
      _get('laps', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Weather
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getWeather({Map<String, dynamic>? queryParameters}) =>
      _get('weather', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Race Control (flags, SC, VSC, DRS zones, penalties)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getRaceControl({
    Map<String, dynamic>? queryParameters,
  }) => _get('race_control', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Tyre Stints
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getStints({Map<String, dynamic>? queryParameters}) =>
      _get('stints', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Pit Stops
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getPits({Map<String, dynamic>? queryParameters}) =>
      _get('pit', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Intervals (gap to leader / gap ahead)
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> getIntervals({Map<String, dynamic>? queryParameters}) =>
      _get('intervals', queryParameters: queryParameters);

  // ---------------------------------------------------------------------------
  // Private helper
  // ---------------------------------------------------------------------------
  Future<List<dynamic>> _get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      if (response.data is List) {
        final data = response.data as List<dynamic>;
        
        // HIGH AVAILABILITY FALLBACK: 
        // If the custom backend ingestor hasn't processed the data yet (returns empty),
        // fallback directly to the official OpenF1 API so the user always sees data.
        if (data.isEmpty) {
          final fallbackData = await _tryFallback(endpoint, queryParameters);
          if (fallbackData != null && fallbackData.isNotEmpty) {
            return fallbackData;
          }
        }
        
        return data;
      }
      throw Exception('Unexpected API response format for $endpoint');
    } catch (e) {
      // HIGH AVAILABILITY FALLBACK:
      // If the custom backend is completely down (500, timeout, connection refused),
      // fallback to the official API.
      final fallbackData = await _tryFallback(endpoint, queryParameters);
      if (fallbackData != null) {
        return fallbackData;
      }
      
      if (e is DioException) {
        throw _handleError(e, endpoint);
      }
      throw Exception('[$endpoint] Unexpected error: $e');
    }
  }

  Future<List<dynamic>?> _tryFallback(String endpoint, Map<String, dynamic>? queryParameters) async {
    try {
      final fallbackResponse = await _dio.get(
        'https://api.openf1.org/v1/$endpoint',
        queryParameters: queryParameters,
      );
      if (fallbackResponse.data is List) {
        return fallbackResponse.data as List<dynamic>;
      }
    } catch (_) {
      // Ignore fallback errors
    }
    return null;
  }

  Exception _handleError(DioException error, String endpoint) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return Exception('[$endpoint] Connection timed out. Check your network.');
    }
    if (error.type == DioExceptionType.connectionError) {
      return Exception('[$endpoint] No internet connection.');
    }
    if (error.response != null) {
      return Exception(
        '[$endpoint] Server error ${error.response?.statusCode}.',
      );
    }
    return Exception('[$endpoint] Network error. Please try again.');
  }
}
