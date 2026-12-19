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

  Future<List<MeetingModel>> getMeetings({int? year}) async {
    year ??= getAppNow().year;
    var raw = await _service.getMeetings(queryParameters: {'year': year});
    
    int fallbackYear = year;
    while (raw.isEmpty && fallbackYear > 2023) {
      fallbackYear--;
      raw = await _service.getMeetings(queryParameters: {'year': fallbackYear});
    }

    return raw
        .map((j) => MeetingModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }
}
