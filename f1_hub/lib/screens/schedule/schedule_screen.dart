import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../data/models/meeting_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/session_provider.dart';
import '../../data/models/session_model.dart';
import '../../providers/timezone_provider.dart';
import '../../core/utils/app_utils.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  final GlobalKey _nextRaceKey = GlobalKey();
  bool _hasScrolled = false;

  void _scrollToNextRace() {
    if (_hasScrolled || _nextRaceKey.currentContext == null) return;
    _hasScrolled = true;
    Scrollable.ensureVisible(
      _nextRaceKey.currentContext!,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: 0.1, // Leave a little margin at top
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNextRace());

    final meetingsAsync = ref.watch(meetingsProvider);
    final nextMeetingAsync = ref.watch(nextMeetingProvider);
    final allSessionsAsync = ref.watch(allSessionsProvider);
    final timezone = ref.watch(timezoneProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${getAppNow().year} CHAMPIONSHIP',
                    style: AppTypography.labelMedium.copyWith(
                      letterSpacing: 2.0,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SEASON CALENDAR',
                    style: AppTypography.displayMedium.copyWith(fontSize: 32),
                  ),
                  const SizedBox(height: 6),
                  meetingsAsync.when(
                    data: (allMeetings) {
                      final raceMeetings = allMeetings.where((m) => !m.meetingName.toLowerCase().contains('testing')).toList();
                      final now = getAppNow();
                      final completed =
                          raceMeetings.where((m) => m.dateStart != null && m.dateStart!.isBefore(now)).length;
                      return Text(
                        '24 ROUNDS · $completed COMPLETED',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: 1.5,
                        ),
                      );
                    },
                    loading: () => Text(
                      'Loading...',
                      style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary),
                    ),
                    error: (_, __) => const SizedBox(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Race timeline
            Expanded(
              child: meetingsAsync.when(
                data: (allMeetings) {
                  final raceMeetings = allMeetings.where((m) => !m.meetingName.toLowerCase().contains('testing')).toList();
                  return allSessionsAsync.when(
                    data: (allSessions) {
                      return _buildTimeline(raceMeetings, allSessions, nextMeetingAsync.when(data: (m) => m, loading: () => null, error: (_, __) => null), timezone);
                    },
                    loading: () => _buildTimeline(raceMeetings, [], nextMeetingAsync.when(data: (m) => m, loading: () => null, error: (_, __) => null), timezone),
                    error: (_, __) => _buildTimeline(raceMeetings, [], nextMeetingAsync.when(data: (m) => m, loading: () => null, error: (_, __) => null), timezone),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.f1Red),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.f1Red, size: 40),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load schedule',
                        style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => ref.refresh(meetingsProvider),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.f1Red),
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(
    List<MeetingModel> meetings,
    List<SessionModel> allSessions,
    MeetingModel? nextMeeting,
    AppTimezone timezone,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Column(
        children: List.generate(meetings.length, (index) {
          final m = meetings[index];
          final isNext = nextMeeting?.meetingKey == m.meetingKey;
          final now = getAppNow();
          final isCompleted = m.dateEnd != null 
              ? m.dateEnd!.isBefore(now)
              : (m.dateStart != null && m.dateStart!.isBefore(now));

          // Sessions for this meeting
          final meetingSessions = allSessions
              .where((s) => s.meetingKey == m.meetingKey)
              .toList()
            ..sort((a, b) =>
                (a.dateStart ?? DateTime(0)).compareTo(b.dateStart ?? DateTime(0)));

          final hasSprint = meetingSessions.any((s) => s.sessionName.toLowerCase().contains('sprint'));

          final item = _buildTimelineItem(
            meeting: m,
            round: index + 1,
            isCompleted: isCompleted,
            isNext: isNext,
            hasSprint: hasSprint,
            sessions: meetingSessions,
            timezone: timezone,
          );

          if (isNext) {
            return Container(key: _nextRaceKey, child: item);
          }
          return item;
        }),
      ),
    );
  }

  Widget _buildTimelineItem({
    required MeetingModel meeting,
    required int round,
    required bool isCompleted,
    required bool isNext,
    required bool hasSprint,
    required List<SessionModel> sessions,
    required AppTimezone timezone,
  }) {
    final Color accentColor = isNext
        ? AppColors.f1Red
        : isCompleted
            ? AppColors.textTertiary
            : AppColors.textSecondary;

    // Get race session date for display
    final raceSession = sessions.lastWhere(
      (s) => s.sessionName == 'Race',
      orElse: () => sessions.isNotEmpty ? sessions.last : SessionModel(
        sessionKey: 0, meetingKey: 0, sessionName: '', sessionType: '',
        location: '', countryName: '', countryCode: '', circuitShortName: '', year: getAppNow().year,
      ),
    );

    final raceDateStr = raceSession.dateStart != null
        ? formatDateTimeInZone(raceSession.dateStart!, timezone, 'd MMM')
        : (meeting.dateStart != null ? formatDateTimeInZone(meeting.dateStart!, timezone, 'd MMM') : '—');

    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline column
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  // Dot
                  if (isCompleted)
                    const Padding(
                      padding: EdgeInsets.only(top: 15),
                      child: Icon(Icons.check_circle, color: Color(0xFF52E252), size: 18),
                    )
                  else
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 18),
                      decoration: BoxDecoration(
                        color: isNext ? AppColors.f1Red : AppColors.divider,
                        shape: BoxShape.circle,
                        border: isNext
                            ? Border.all(color: AppColors.f1RedLight, width: 2)
                            : null,
                        boxShadow: isNext ? [BoxShadow(color: AppColors.f1Red.withValues(alpha: 0.5), blurRadius: 8)] : null,
                      ),
                    ),
                  // Line
                  Expanded(
                    child: Container(
                      width: 1,
                      color: AppColors.divider,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    // Round badge + flag
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.15),
                            border: Border.all(color: accentColor.withValues(alpha: 0.4)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'R${round.toString().padLeft(2, '0')}',
                            style: AppTypography.labelSmall.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppUtils.getFlagEmoji(meeting.countryCode),
                          style: const TextStyle(fontSize: 16),
                        ),
                        if (hasSprint) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.racingGold.withValues(alpha: 0.15),
                              border: Border.all(color: AppColors.racingGold.withValues(alpha: 0.4)),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'SPRINT',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.racingGold,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                        if (isNext) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.f1Red),
                            child: Text(
                              'NEXT',
                              style: AppTypography.liveLabel.copyWith(fontSize: 9),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          raceDateStr,
                          style: AppTypography.labelSmall.copyWith(color: accentColor),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),
                    Text(
                      meeting.meetingName,
                      style: AppTypography.headlineSmall.copyWith(
                        color: isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          '${meeting.circuitShortName} · ${meeting.location}',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),

                    // Session rows (if available)
                    if (sessions.isNotEmpty)
                      _ExpandableSessionsList(
                        sessions: sessions,
                        timezone: timezone,
                        initiallyExpanded: isNext,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionRow(SessionModel session, AppTimezone timezone) {
    final dateStr = session.dateStart != null
        ? '${formatDateTimeInZone(session.dateStart!, timezone, 'EEE, d MMM · HH:mm')} ${timezone.displayName}'
        : '—';

    final Color statusColor = session.isLive
        ? AppColors.f1Red
        : session.isCompleted
            ? AppColors.textTertiary
            : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Row(
        children: [
          Container(width: 3, height: 3, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              session.sessionName.toUpperCase(),
              style: AppTypography.labelSmall.copyWith(color: statusColor, fontSize: 10),
            ),
          ),
          Text(
            dateStr,
            style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10),
          ),
          if (session.isLive) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: AppColors.f1Red,
              child: Text('LIVE', style: AppTypography.liveLabel.copyWith(fontSize: 8)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpandableSessionsList extends StatefulWidget {
  final List<SessionModel> sessions;
  final AppTimezone timezone;
  final bool initiallyExpanded;

  const _ExpandableSessionsList({
    required this.sessions,
    required this.timezone,
    required this.initiallyExpanded,
  });

  @override
  State<_ExpandableSessionsList> createState() => _ExpandableSessionsListState();
}

class _ExpandableSessionsListState extends State<_ExpandableSessionsList> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sessions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isExpanded ? 'HIDE SESSIONS' : 'VIEW SESSIONS',
                  style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, letterSpacing: 1.0),
                ),
                const SizedBox(width: 4),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded) ...[
          const SizedBox(height: 4),
          ...widget.sessions.map((s) => _buildSessionRowLocal(s, widget.timezone)),
        ],
      ],
    );
  }

  Widget _buildSessionRowLocal(SessionModel session, AppTimezone timezone) {
    final dateStr = session.dateStart != null
        ? '${formatDateTimeInZone(session.dateStart!, timezone, 'EEE, d MMM · HH:mm')} ${timezone.displayName}'
        : '—';

    final Color statusColor = session.isLive
        ? AppColors.f1Red
        : session.isCompleted
            ? AppColors.textTertiary
            : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Row(
        children: [
          Container(width: 3, height: 3, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              session.sessionName.toUpperCase(),
              style: AppTypography.labelSmall.copyWith(color: statusColor, fontSize: 10),
            ),
          ),
          Text(
            dateStr,
            style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10),
          ),
          if (session.isLive) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: AppColors.f1Red,
              child: Text('LIVE', style: AppTypography.liveLabel.copyWith(fontSize: 8)),
            ),
          ],
        ],
      ),
    );
  }
}

