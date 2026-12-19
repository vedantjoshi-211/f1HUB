import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/openf1_service.dart';
import '../models/session_model.dart';
import '../../core/utils/time_utils.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(ref.watch(openF1ServiceProvider));
});

class SessionRepository {
  final OpenF1Service _service;
  SessionRepository(this._service);

  Future<List<SessionModel>> getSessionsByYear({int? year}) async {
    year ??= getAppNow().year;
    var raw = await _service.getSessions(queryParameters: {'year': year});
    
    int fallbackYear = year;
    while (raw.isEmpty && fallbackYear > 2023) {
      fallbackYear--;
      raw = await _service.getSessions(queryParameters: {'year': fallbackYear});
    }

    return raw
        .map((j) => SessionModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// Fetch all sessions for a given meeting.
  Future<List<SessionModel>> getSessionsForMeeting(int meetingKey) async {
    final raw = await _service.getSessions(
      queryParameters: {'meeting_key': meetingKey},
    );
    final sessions = raw
        .map((j) => SessionModel.fromJson(j as Map<String, dynamic>))
        .toList();
    // Sort by start time ascending (IST)
    sessions.sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
    return sessions;
  }

  /// Fetch the most relevant session to display in the Pitwall:
  ///  1. A currently LIVE session (any type)
  ///  2. The next UPCOMING session in the current year
  ///  3. The most recently COMPLETED session in the current year
  Future<SessionModel?> getRelevantSession() async {
    final allSessions = await getSessionsByYear();
    if (allSessions.isEmpty) return null;
    final now = getAppNow();

    // 1. Is anything live right now?
    final live = allSessions.where((s) => s.isLive).toList();
    if (live.isNotEmpty) {
      // Prefer Race > Sprint > Qualifying > Practice if multiple are somehow live
      for (final type in ['Race', 'Sprint', 'Qualifying', 'Practice']) {
        final match = live.where((s) => s.sessionName.contains(type)).toList();
        if (match.isNotEmpty) return match.last;
      }
      return live.last;
    }

    // 2. Most recently completed session (users prefer seeing latest data over a blank upcoming screen)
    final completed = allSessions
        .where((s) => s.isCompleted)
        .toList();
    if (completed.isNotEmpty) {
      completed.sort((a, b) => (b.dateEnd ?? b.dateStart ?? DateTime(0))
          .compareTo(a.dateEnd ?? a.dateStart ?? DateTime(0)));
      return completed.first;
    }

    // 3. Next upcoming session (fallback if no sessions are completed yet)
    final upcoming = allSessions
        .where((s) => s.dateStart != null && s.dateStart!.isAfter(now))
        .toList();
    if (upcoming.isNotEmpty) {
      upcoming.sort((a, b) => a.dateStart!.compareTo(b.dateStart!));
      return upcoming.first;
    }

    return allSessions.last;
  }

  /// Find the next upcoming race session from a list of all sessions.
  Future<SessionModel?> getNextRaceSession() async {
    final allSessions = await getSessionsByYear();
    final now = getAppNow();
    // Find the first Race session that hasn't ended yet
    final upcoming = allSessions.where((s) =>
      s.sessionName == 'Race' &&
      (s.dateEnd ?? s.dateStart) != null &&
      (s.dateEnd ?? s.dateStart)!.isAfter(now)
    ).toList();
    if (upcoming.isEmpty) {
      final pastRaces = allSessions.where((s) => s.sessionName == 'Race').toList();
      if (pastRaces.isNotEmpty) {
        pastRaces.sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
        return pastRaces.last;
      }
      return null;
    }
    upcoming.sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
    return upcoming.first;
  }
}
