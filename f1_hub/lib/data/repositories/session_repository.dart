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

  /// Fetch all sessions for a given year.
  Future<List<SessionModel>> getSessionsByYear({int? year}) async {
    year ??= getAppNow().year;
    final raw = await _service.getSessions(queryParameters: {'year': year});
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

  /// Fetch the latest session.
  Future<SessionModel?> getLatestSession() async {
    final raw = await _service.getSessions(
      queryParameters: {'session_key': 'latest'},
    );
    if (raw.isEmpty) return null;
    return SessionModel.fromJson(raw.first as Map<String, dynamic>);
  }

  /// Find the next upcoming race session from a list of all sessions.
  Future<SessionModel?> getNextRaceSession() async {
    final allSessions = await getSessionsByYear();
    final now = getAppNow();
    // Find the first Race session that hasn't ended yet
    final upcoming = allSessions.where((s) =>
      s.sessionName == 'Race' &&
      s.dateStart != null &&
      s.dateStart!.isAfter(now)
    ).toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.dateStart!.compareTo(b.dateStart!));
    return upcoming.first;
  }
}
