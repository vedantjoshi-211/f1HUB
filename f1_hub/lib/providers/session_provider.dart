import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/session_model.dart';
import '../data/repositories/session_repository.dart';
import '../core/utils/time_utils.dart';

/// Most relevant session to display (live > next upcoming > latest completed)
final latestSessionProvider = FutureProvider<SessionModel?>((ref) async {
  final repo = ref.watch(sessionRepositoryProvider);
  return repo.getRelevantSession();
});

/// Next Race session (for countdown calculation)
final nextRaceSessionProvider = FutureProvider<SessionModel?>((ref) async {
  final repo = ref.watch(sessionRepositoryProvider);
  return repo.getNextRaceSession();
});

/// All sessions for a specific meeting key
final sessionsForMeetingProvider =
    FutureProvider.family<List<SessionModel>, int>((ref, meetingKey) async {
  final repo = ref.watch(sessionRepositoryProvider);
  return repo.getSessionsForMeeting(meetingKey);
});

/// All sessions for current year grouped by meeting
final allSessionsProvider = FutureProvider<List<SessionModel>>((ref) async {
  final repo = ref.watch(sessionRepositoryProvider);
  final year = getAppNow().year;
  return repo.getSessionsByYear(year: year);
});
