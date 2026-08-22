import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/meeting_model.dart';
import '../data/repositories/meeting_repository.dart';
import '../core/utils/time_utils.dart';
import 'session_provider.dart';

/// All meetings for the current year sorted by dateStart
final meetingsProvider = FutureProvider<List<MeetingModel>>((ref) async {
  final repo = ref.watch(meetingRepositoryProvider);
  final year = getAppNow().year;
  final meetings = await repo.getMeetings(year: year);
  meetings.sort((a, b) => (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));
  return meetings;
});

/// First upcoming (next) meeting from the current calendar
final nextMeetingProvider = FutureProvider<MeetingModel?>((ref) async {
  final meetings = await ref.watch(meetingsProvider.future);
  final allSessions = await ref.watch(allSessionsProvider.future);
  final now = getAppNow();
  
  return meetings.firstWhere(
    (m) {
      // Find the Race session for this meeting
      final meetingSessions = allSessions.where((s) => s.meetingKey == m.meetingKey).toList();
      if (meetingSessions.isNotEmpty) {
        final raceSession = meetingSessions.lastWhere(
          (s) => s.sessionName == 'Race', 
          orElse: () => meetingSessions.last
        );
        
        final sessionEnd = raceSession.dateEnd ?? 
                           (raceSession.dateStart?.add(const Duration(hours: 3)));
                           
        if (sessionEnd != null) {
          return sessionEnd.isAfter(now);
        }
      }
      
      // Fallback to meeting date
      return (m.dateEnd ?? m.dateStart) != null && (m.dateEnd ?? m.dateStart)!.isAfter(now);
    },
    orElse: () => meetings.last,
  );
});

/// Past (completed) meetings — where dateEnd is before now
final completedMeetingsProvider = FutureProvider<List<MeetingModel>>((ref) async {
  final meetings = await ref.watch(meetingsProvider.future);
  final now = getAppNow();
  return meetings.where((m) => (m.dateEnd ?? m.dateStart) != null && (m.dateEnd ?? m.dateStart)!.isBefore(now)).toList();
});
