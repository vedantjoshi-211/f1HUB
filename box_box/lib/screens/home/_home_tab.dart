import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../core/utils/app_utils.dart';
import '../../data/models/meeting_model.dart';
import '../../data/models/session_model.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/live_timing_provider.dart';
import '../../providers/standings_provider.dart';
import '../../providers/timezone_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/news_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../services/notification_service.dart';
import '../notifications_screen.dart';
import '../news/news_list_screen.dart';
import '../news/news_widget.dart';
import '../news/news_detail_screen.dart';
import '../profile/profile_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../widgets/banner_ad_widget.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  late Timer _timer;
  DateTime _now = getAppNow();

  @override
  void initState() {
    super.initState();
    // Update time every second for countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = getAppNow());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNotificationPermission();
    });
  }

  Future<void> _checkNotificationPermission() async {
    try {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      final status = settings.authorizationStatus;
      // Only show the dialog if not yet granted
      if (status != AuthorizationStatus.authorized &&
          status != AuthorizationStatus.provisional) {
        if (!mounted) return;
        _showPermissionDialog(alreadyDenied: status == AuthorizationStatus.denied);
      }
    } catch (e) {
      debugPrint('⚠️ Error checking notification settings: $e');
    }
  }

  void _showPermissionDialog({bool alreadyDenied = false}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.f1Red.withValues(alpha: 0.5), width: 1.5),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.f1Red.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_active, color: AppColors.f1Red, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'ENABLE NOTIFICATIONS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Allow notifications for latest updates!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              alreadyDenied
                  ? 'Notifications are currently blocked. Please go to Settings › Apps › BOX BOX › Notifications to enable them.'
                  : 'Get instant alerts for breaking motorsport news, live race updates, qualifying results, and paddock highlights directly on your device.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'NOT NOW',
              style: TextStyle(color: AppColors.textTertiary, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.f1Red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              if (alreadyDenied) {
                // Permission already denied — Android won't show system dialog again.
                // Guide user to device settings instead.
                openAppSettings();
              } else {
                // First time — show the native system permission dialog.
                try {
                  final settings = await FirebaseMessaging.instance.requestPermission(
                    alert: true,
                    badge: true,
                    sound: true,
                  );
                  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
                    NotificationService.instance.registerToken();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notifications enabled! 🏎️'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
                    if (mounted) {
                      _showPermissionDialog(alreadyDenied: true);
                    }
                  }
                } catch (e) {
                  debugPrint('⚠️ Error requesting notification permission: $e');
                }
              }
            },
            child: Text(
              alreadyDenied ? 'OPEN SETTINGS' : 'ALLOW',
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  /// Builds a circular avatar for the app bar showing user photo or initials.
  Widget _buildProfileAvatar() {
    final user = FirebaseAuth.instance.currentUser;
    final photoUrl = user?.photoURL;

    String initials = 'F';
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      final parts = user.displayName!.trim().split(' ');
      if (parts.length >= 2) {
        initials = '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      } else if (parts.first.isNotEmpty) {
        initials = parts.first[0].toUpperCase();
      }
    } else if (user?.email != null && user!.email!.contains('@')) {
      initials = user.email!.split('@').first[0].toUpperCase();
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.f1Red.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.f1Red.withOpacity(0.25),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: photoUrl != null
            ? Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildInitialsCircle(initials),
              )
            : _buildInitialsCircle(initials),
      ),
    );
  }

  Widget _buildInitialsCircle(String initials) {
    return Container(
      color: const Color(0xFF1A0000),
      child: Center(
        child: Text(
          initials,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.f1Red,
            fontWeight: FontWeight.w900,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextRaceSessionAsync = ref.watch(nextRaceSessionProvider);
    final nextMeetingAsync = ref.watch(nextMeetingProvider);
    final latestSessionAsync = ref.watch(latestSessionProvider);
    final completedMeetingsAsync = ref.watch(completedMeetingsProvider);
    final timezone = ref.watch(timezoneProvider);

    return CustomScrollView(
      slivers: [
        // App bar
        SliverAppBar(
          backgroundColor: AppColors.backgroundPrimary,
          pinned: true,
          expandedHeight: 70,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo.png', height: 32, fit: BoxFit.contain),
              const SizedBox(width: 12),
              Text(
                'BOX BOX',
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            Builder(
              builder: (context) {
                final unreadCount = ref.watch(unreadCountProvider);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Notifications',
                      icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 24),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                      },
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: 8,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.backgroundPrimary, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.f1Red.withOpacity(0.6),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Center(
                            child: Text(
                              unreadCount > 99 ? '99+' : '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            PopupMenuButton<AppTimezone>(
              initialValue: ref.watch(timezoneProvider),
              icon: Row(
                children: [
                  Text(
                    ref.watch(timezoneProvider).displayName,
                    style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                ],
              ),
              color: AppColors.backgroundCard,
              onSelected: (AppTimezone tz) {
                ref.read(timezoneProvider.notifier).setTimezone(tz);
              },
              itemBuilder: (BuildContext context) {
                return [
                  const PopupMenuItem<AppTimezone>(
                    enabled: false,
                    child: Text('TIME ZONES', style: TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  ),
                  ...AppTimezone.values.map((AppTimezone tz) {
                    return PopupMenuItem<AppTimezone>(
                      value: tz,
                      child: Text(tz.displayName, style: const TextStyle(color: Colors.white)),
                    );
                  }),
                ];
              },
            ),
            IconButton(
              tooltip: 'My Profile',
              icon: _buildProfileAvatar(),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.divider),
          ),
        ),

        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- LIVE STATUS BAR ---
              _buildStatusBar(latestSessionAsync),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- NEXT RACE SECTION ---
                    _buildSectionHeader('NEXT RACE', 'GRAND PRIX'),
                    const SizedBox(height: 12),
                    nextRaceSessionAsync.when(
                      data: (session) => nextMeetingAsync.when(
                        data: (meeting) => _buildNextRaceHero(session, meeting, timezone),
                        loading: () => _loadingCard(),
                        error: (_, __) => _buildNextRaceHero(session, null, timezone),
                      ),
                      loading: () => _loadingCard(),
                      error: (e, _) => _errorCard('Failed to load race data', () => ref.refresh(nextRaceSessionProvider)),
                    ),
                    const SizedBox(height: 32),

                    // --- CHAMPIONSHIP LEADER --- (static data — OpenF1 limitation)
                    _buildSectionHeader('STANDINGS', 'CHAMPIONSHIP LEADER'),
                    const SizedBox(height: 12),
                    _buildChampionshipLeaderCard(),
                    const SizedBox(height: 32),

                    // --- RECENT RACES ---
                    _buildSectionHeader('LATEST', 'COMPLETED RACES'),
                    const SizedBox(height: 12),
                    completedMeetingsAsync.when(
                      data: (meetings) => _buildCompletedRacesRow(meetings),
                      loading: () => _loadingCard(height: 120),
                      error: (_, __) => const SizedBox(),
                    ),
                    const SizedBox(height: 32),

                    // --- BANNER AD ---
                    const BannerAdWidget(),
                    const SizedBox(height: 16),

                    // --- LATEST NEWS ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionHeader('LATEST', 'F1 NEWS'),
                        TextButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const NewsListScreen()));
                          },
                          child: const Text('SHOW MORE', style: TextStyle(color: AppColors.f1Red)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ref.watch(newsProvider('All')).when(
                      data: (articles) {
                        if (articles.isEmpty) {
                          return GestureDetector(
                            onTap: () => ref.refresh(newsProvider('All')),
                            child: Container(
                              height: 80,
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.refresh, color: AppColors.textTertiary, size: 24),
                                  const SizedBox(height: 6),
                                  Text('No articles yet. Tap to refresh.',
                                      style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary)),
                                ],
                              ),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 220,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: articles.length > 5 ? 5 : articles.length,
                            itemBuilder: (context, index) {
                              return NewsCardWidget(
                                news: articles[index],
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(news: articles[index])));
                                },
                              );
                            },
                          ),
                        );
                      },
                      loading: () => _loadingCard(height: 220),
                      error: (e, _) => GestureDetector(
                        onTap: () => ref.refresh(newsProvider('All')),
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.divider),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_off_rounded, color: AppColors.f1Red, size: 22),
                              const SizedBox(height: 6),
                              Text('Could not load news. Tap to retry.',
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBar(AsyncValue<SessionModel?> latestSessionAsync) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A))),
      ),
      child: latestSessionAsync.when(
        data: (session) {
          if (session == null) {
            return Row(children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.textTertiary, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('NO ACTIVE SESSION', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, letterSpacing: 1.5)),
            ]);
          }

          // Check live weather
          final weatherAsync = ref.watch(sessionWeatherProvider(session.sessionKey));
          final weather = weatherAsync.when(data: (w) => w, loading: () => null, error: (_, __) => null);
          final isLive = session.isLive;

          return Row(
            children: [
              if (session.isCompleted)
                const Icon(Icons.check_circle, color: Color(0xFF52E252), size: 12)
              else
                Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    color: isLive ? AppColors.f1Red : AppColors.textTertiary,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isLive
                      ? 'LIVE  ·  ${session.sessionName.toUpperCase()} ${session.location.toUpperCase()}'
                          '${weather != null ? ' /// AIR ${weather.airTemperature?.toStringAsFixed(0) ?? '--'}°C /// TRACK ${weather.trackTemperature?.toStringAsFixed(0) ?? '--'}°C' : ''}'
                      : '${session.sessionName.toUpperCase()} · ${session.location.toUpperCase()} · ${session.isCompleted ? 'COMPLETED' : 'UPCOMING'}',
                  style: AppTypography.labelSmall.copyWith(
                    color: isLive ? AppColors.textSecondary : AppColors.textTertiary,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        },
        loading: () => Row(children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.textTertiary, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text('LOADING...', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, letterSpacing: 1.5)),
        ]),
        error: (_, __) => const SizedBox(),
      ),
    );
  }

  Widget _buildNextRaceHero(SessionModel? raceSession, MeetingModel? meeting, AppTimezone timezone) {
    // Calculate real countdown to the race session start
    Duration countdown = Duration.zero;
    String raceName = meeting?.meetingName ?? 'Next Grand Prix';
    String location = meeting != null ? '${meeting.circuitShortName} · ${meeting.location}' : '';

    if (raceSession?.dateStart != null) {
      final diff = raceSession!.dateStart!.difference(_now);
      countdown = diff.isNegative ? Duration.zero : diff;
    }

    final d = countdown.inDays;
    final h = countdown.inHours.remainder(24).toString().padLeft(2, '0');
    final m = countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = countdown.inSeconds.remainder(60).toString().padLeft(2, '0');

    final raceDateStr = raceSession?.dateStart != null
        ? '${formatDateTimeInZone(raceSession!.dateStart!, timezone, 'd MMM · HH:mm')} ${timezone.displayName}'
        : '—';

    // Flag removed to prevent rendering issues on Windows

    final roundStr = meeting != null ? 'NEXT RACE' : 'NEXT RACE';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.f1Red.withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.f1Red.withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: -10,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            // Aggressive angled background stripe
            Positioned(
              right: -50,
              bottom: -50,
              top: -50,
              child: Transform.rotate(
                angle: -0.35,
                child: Container(
                  width: 140,
                  color: AppColors.f1Red.withOpacity(0.08),
                ),
              ),
            ),
            // Skewed left accent bar
            Positioned(
              left: -15,
              top: -10,
              bottom: -10,
              child: Transform(
                transform: Matrix4.skewX(-0.2),
                child: Container(width: 20, color: AppColors.f1Red),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 14, bottom: 14, right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Skewed "NEXT RACE" Badge
                  Transform(
                    transform: Matrix4.skewX(-0.2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.f1Red, Color(0xFF990000)],
                        ),
                      ),
                      child: Transform(
                        transform: Matrix4.skewX(0.2), // Un-skew text
                        child: Text(
                          roundStr,
                          style: GoogleFonts.titilliumWeb(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          raceName.toUpperCase(),
                          style: GoogleFonts.orbitron(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.0,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 24,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6B00), // Fancode Orange
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 14),
                          label: Text(
                            'WATCH LIVE',
                            style: GoogleFonts.titilliumWeb(fontWeight: FontWeight.bold, fontSize: 9, letterSpacing: 0.5),
                          ),
                          onPressed: () async {
                            final url = Uri.parse('https://fancode.onelink.me/tTJR/dqn4zbgp');
                            try {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            } catch (e) {
                              debugPrint('Could not launch fancode: $e');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 11, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(location, style: AppTypography.bodySmall.copyWith(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  const SizedBox(height: 14),
                  // Countdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _countdownUnit('$d', 'DAYS'),
                      _countdownSeparator(),
                      _countdownUnit(h, 'HRS'),
                      _countdownSeparator(),
                      _countdownUnit(m, 'MIN'),
                      _countdownSeparator(),
                      _countdownUnit(s, 'SEC'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Race date
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.sports_score, size: 14, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                          'RACE: $raceDateStr', 
                          style: GoogleFonts.titilliumWeb(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedRacesRow(List<MeetingModel> meetings) {
    final recent = meetings.reversed.take(4).toList();
    if (recent.isEmpty) {
      return Text('No completed races yet.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary));
    }

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recent.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _buildCompactRaceCard(recent[i]),
      ),
    );
  }

  Widget _buildCompactRaceCard(MeetingModel m) {
    String flag = AppUtils.getFlagEmoji(m.countryCode);

    final dateStr = m.dateStart != null ? DateFormat('d MMM').format(m.dateStart!) : '—';

    return Container(
      width: 130,
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 18)),
              const Spacer(),
              const Icon(Icons.check_circle, color: Color(0xFF52E252), size: 14),
            ],
          ),
          const Spacer(),
          Text(
            m.meetingName,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(dateStr, style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }

  // Championship leader card — from Jolpi API
  Widget _buildChampionshipLeaderCard() {
    final standingsAsync = ref.watch(driverStandingsProvider);
    
    return standingsAsync.when(
      data: (drivers) {
        if (drivers.isEmpty) return const SizedBox.shrink();
        final leader = drivers.first;
        
        final constructorId = leader.constructorId.toLowerCase();
        Color teamColor = AppColors.f1Red;
        if (constructorId.contains('red_bull')) {
          teamColor = const Color(0xFF3671C6);
        } else if (constructorId.contains('mclaren')) teamColor = const Color(0xFFFF8000);
        else if (constructorId.contains('ferrari')) teamColor = const Color(0xFFE8002D);
        else if (constructorId.contains('mercedes')) teamColor = const Color(0xFF27F4D2);
        else if (constructorId.contains('aston_martin')) teamColor = const Color(0xFF229971);
        
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: teamColor.withOpacity(0.4), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: teamColor.withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: -10,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              children: [
                // Angled background stripe for team color
                Positioned(
                  right: -50,
                  bottom: -50,
                  top: -50,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: Container(
                      width: 140,
                      color: teamColor.withOpacity(0.08),
                    ),
                  ),
                ),
                // Skewed left bar
                Positioned(
                  left: -15,
                  top: -10,
                  bottom: -10,
                  child: Transform(
                    transform: Matrix4.skewX(-0.2),
                    child: Container(width: 20, color: teamColor),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: AppColors.racingGold.withOpacity(0.4), blurRadius: 10, spreadRadius: -2)
                          ]
                        ),
                        child: Center(
                          child: Text('P1', style: AppTypography.titleMedium.copyWith(fontSize: 12, color: Colors.black, fontWeight: FontWeight.w900)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${leader.givenName} ${leader.familyName}'.toUpperCase(), 
                              style: GoogleFonts.orbitron(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 0.5, color: Colors.white), 
                              maxLines: 1, 
                              overflow: TextOverflow.ellipsis
                            ),
                            const SizedBox(height: 2),
                            Text(
                              leader.constructorName.toUpperCase(), 
                              style: GoogleFonts.titilliumWeb(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: teamColor), 
                              maxLines: 1, 
                              overflow: TextOverflow.ellipsis
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            leader.points, 
                            style: GoogleFonts.orbitron(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, shadows: [
                              Shadow(color: AppColors.racingGold.withOpacity(0.6), blurRadius: 10)
                            ]),
                          ),
                          Text('PTS', style: GoogleFonts.titilliumWeb(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: AppColors.racingGold)),
                        ],
                      ),
                    ],
                  ), 
                ), 
              ], 
            ), 
          ), 
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildSectionHeader(String subtitle, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(subtitle, style: AppTypography.labelMedium.copyWith(letterSpacing: 2.0, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(title, style: AppTypography.displayMedium.copyWith(fontSize: 28)),
      ],
    );
  }

  Widget _countdownUnit(String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 3, offset: const Offset(0, 2))
            ],
          ),
          child: Text(
            value, 
            style: GoogleFonts.orbitron(
              fontSize: 18, 
              fontWeight: FontWeight.w900, 
              color: Colors.white,
              shadows: [Shadow(color: AppColors.f1Red.withOpacity(0.8), blurRadius: 6)]
            )
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label, 
          style: GoogleFonts.titilliumWeb(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: AppColors.f1Red)
        ),
      ],
    );
  }

  Widget _countdownSeparator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            ':', 
            style: GoogleFonts.orbitron(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.f1Red.withOpacity(0.5))
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _loadingCard({double height = 180}) {
    return _SkeletonPulse(
      child: Container(
        height: height,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 20, width: 100, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 16),
            Container(height: 32, width: 200, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 16),
            Expanded(child: Container(decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)))),
          ],
        ),
      ),
    );
  }
  Widget _errorCard(String msg, VoidCallback retry) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.f1Red.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(msg, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: retry,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.f1Red),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }
}

class _SkeletonPulse extends StatefulWidget {
  final Widget child;
  const _SkeletonPulse({required this.child});

  @override
  State<_SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<_SkeletonPulse> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: widget.child,
    );
  }
}
