import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/openf1_service.dart';
import '../models/meeting_model.dart';
import '../../core/utils/time_utils.dart';

final meetingRepositoryProvider = Provider<MeetingRepository>((ref) {
  return MeetingRepository(ref.watch(openF1ServiceProvider));
});

class MeetingRepository {
  final OpenF1Service _service;
  MeetingRepository(this._service);

  /// Fetch all meetings for the given year (defaults to current year).
  Future<List<MeetingModel>> getMeetings({int? year}) async {
    year ??= getAppNow().year;
    final raw = await _service.getMeetings(queryParameters: {'year': year});
    return raw
        .map((j) => MeetingModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}
