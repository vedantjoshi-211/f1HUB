import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/meeting_model.dart';
import '../data/repositories/meeting_repository.dart';
import '../core/utils/time_utils.dart';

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
  final now = getAppNow();
  return meetings.firstWhere(
    (m) => m.dateStart != null && m.dateStart!.isAfter(now),
    orElse: () => meetings.last,
  );
});

/// Past (completed) meetings — where dateStart is before now
final completedMeetingsProvider = FutureProvider<List<MeetingModel>>((ref) async {
  final meetings = await ref.watch(meetingsProvider.future);
  final now = getAppNow();
  return meetings.where((m) => m.dateStart != null && m.dateStart!.isBefore(now)).toList();
});
