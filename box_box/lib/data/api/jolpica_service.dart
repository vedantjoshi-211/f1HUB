import 'package:dio/dio.dart';

class JolpicaService {
  final Dio _dio = Dio();

  /// Fetches the latest driver standings.
  /// Returns a map of Driver Code (e.g. "ANT", "VER") to a map of their stats.
  Future<Map<String, Map<String, dynamic>>> getDriverStandings() async {
    try {
      final response = await _dio.get('https://api.jolpi.ca/ergast/f1/current/driverStandings.json');
      final data = response.data;
      
      final standingsList = data['MRData']['StandingsTable']['StandingsLists'] as List<dynamic>;
      if (standingsList.isEmpty) return {};

      final driverStandings = standingsList[0]['DriverStandings'] as List<dynamic>;
      
      final Map<String, Map<String, dynamic>> standings = {};
      for (final standing in driverStandings) {
        final code = standing['Driver']['code'] as String?;
        if (code != null) {
          standings[code] = {
            'position': int.tryParse(standing['position'].toString()) ?? 0,
            'points': int.tryParse(standing['points'].toString()) ?? 0,
            'wins': int.tryParse(standing['wins'].toString()) ?? 0,
          };
        }
      }
      return standings;
    } catch (e) {
      print('Error fetching Jolpica standings: $e');
      return {};
    }
  }
}
