import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ErgastService {
  final Dio _dio;
  
  // Using the Jolpi F1 API which is an up-to-date mirror of the Ergast API
  final String _baseUrl = 'https://api.jolpi.ca/ergast/f1';

  ErgastService() : _dio = Dio() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 15);
  }

  Future<List<dynamic>> getDriverStandings({int? year}) async {
    try {
      final season = year?.toString() ?? 'current';
      final response = await _dio.get('/$season/driverStandings.json');
      
      final mrData = response.data['MRData'] as Map<String, dynamic>?;
      final standingsTable = mrData?['StandingsTable'] as Map<String, dynamic>?;
      final standingsLists = standingsTable?['StandingsLists'] as List<dynamic>?;
      
      if (standingsLists != null && standingsLists.isNotEmpty) {
        return standingsLists[0]['DriverStandings'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching driver standings: $e');
      throw Exception('Failed to load driver standings');
    }
  }

  Future<List<dynamic>> getConstructorStandings({int? year}) async {
    try {
      final season = year?.toString() ?? 'current';
      final response = await _dio.get('/$season/constructorStandings.json');
      
      final mrData = response.data['MRData'] as Map<String, dynamic>?;
      final standingsTable = mrData?['StandingsTable'] as Map<String, dynamic>?;
      final standingsLists = standingsTable?['StandingsLists'] as List<dynamic>?;
      
      if (standingsLists != null && standingsLists.isNotEmpty) {
        return standingsLists[0]['ConstructorStandings'] as List<dynamic>;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching constructor standings: $e');
      throw Exception('Failed to load constructor standings');
    }
  }
}
