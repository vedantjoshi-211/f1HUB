// =============================================================================
// BOX BOX — Notification Service
// =============================================================================
// Handles Firebase Cloud Messaging (FCM):
//  - Token registration with admin backend
//  - Subscribes device to 'all_users' topic for broadcasts
//  - Local notification storage & deep link navigation
// =============================================================================

import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/network/api_config.dart';
import '../models/news_model.dart';
import '../screens/news/news_list_screen.dart';
import '../screens/news/news_detail_screen.dart';

// ─── Background message handler (must be top-level function) ─────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('🔔 FCM Background message: ${message.messageId}');
  if (message.data['silent'] == 'true') return;
  await NotificationService.saveIncomingMessageToLocal(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static final StreamController<void> _notificationStreamController = StreamController<void>.broadcast();
  static Stream<void> get onNotificationReceived => _notificationStreamController.stream;

  /// Holds a deep-link payload from a notification that launched the app from
  /// terminated (killed) state. The splash screen reads and clears this after
  /// authentication to navigate to the correct screen instead of plain HomeScreen.
  static Map<String, dynamic>? pendingInitialRoute;

  static void notifyListeners() {
    _notificationStreamController.add(null);
  }

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // ---------------------------------------------------------------------------
  // UID-scoped SharedPreferences key helper
  // ---------------------------------------------------------------------------

  /// Returns a SharedPreferences key namespaced by the current user's UID.
  /// Falls back to 'guest' if no user is logged in.
  /// This prevents notification data from leaking between accounts.
  static String prefKey(String key) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return 'uid_${uid}_$key';
  }

  /// Save incoming FCM message to SharedPreferences so it shows in the app notification center.
  /// Uses UID-scoped key so each account has its own notification history.
  static Future<void> saveIncomingMessageToLocal(RemoteMessage message) async {
    try {
      final title = message.notification?.title ?? message.data['title'] ?? 'BOX BOX Notification';
      final body = message.notification?.body ?? message.data['body'] ?? '';
      if (title.isEmpty && body.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final scopedKey = prefKey('local_fcm_notifications');
      final String? existingJson = prefs.getString(scopedKey);
      List<dynamic> list = existingJson != null ? jsonDecode(existingJson) : [];

      final String notifId = message.messageId ?? 'msg_${DateTime.now().millisecondsSinceEpoch}';

      // Avoid duplicates
      if (list.any((item) => item['_id'] == notifId || (item['title'] == title && item['body'] == body))) {
        return;
      }

      final newNotif = {
        '_id': notifId,
        'title': title,
        'body': body,
        'imageUrl': message.notification?.android?.imageUrl ?? message.data['imageUrl'],
        'navigationRoute': message.data['route'] ?? '/home',
        'type': message.data['type'] ?? 'manual',
        'createdAt': DateTime.now().toIso8601String(),
        'isRead': false,
      };

      list.insert(0, newNotif);
      if (list.length > 50) list = list.sublist(0, 50);

      await prefs.setString(scopedKey, jsonEncode(list));
      notifyListeners();
      debugPrint('📥 Saved incoming notification to local storage: $title');
    } catch (e) {
      debugPrint('⚠️ Error saving FCM message to local: $e');
    }
  }

  /// Initialize FCM — called asynchronously after runApp()
  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    _navigatorKey = navigatorKey; // Store immediately for handlePendingPayload
    try {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Request permission on startup as requested
      try {
        final settings = await _messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('Notification permission status: ${settings.authorizationStatus}');
      } catch (e) {
        debugPrint('⚠️ Error requesting notification permission at startup: $e');
      }

      try {
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (e) {
        debugPrint('⚠️ FCM setForegroundNotificationPresentationOptions failed: $e');
      }

      try {
        await _messaging.subscribeToTopic('all_users').timeout(const Duration(seconds: 5));
        debugPrint('✅ Subscribed to FCM topic: all_users');
      } catch (e) {
        debugPrint('⚠️ FCM topic subscription error: $e');
      }

      try {
        const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosInit = DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
        const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
        await _localNotifications.initialize(
          settings: initSettings,
          onDidReceiveNotificationResponse: (details) {
            if (details.payload != null) {
              try {
                final payloadMap = jsonDecode(details.payload!);
                _handleNavigationFromPayload(payloadMap, navigatorKey);
              } catch (e) {
                debugPrint('Error parsing local notification payload: $e');
              }
            }
          },
        );

        const channel = AndroidNotificationChannel(
          'high_importance_channel',
          'High Importance Notifications',
          description: 'This channel is used for important notifications.',
          importance: Importance.high,
        );
        await _localNotifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      } catch (e) {
        debugPrint('⚠️ Local notifications plugin init failed: $e');
      }

      registerToken();

      // Handle terminated launch: store the payload as a pending route.
      // The splash screen will consume it AFTER authentication resolves,
      // preventing the splash's pushReplacement from wiping the deep-link screen.
      _messaging.getInitialMessage().then((initialMessage) {
        if (initialMessage != null) {
          saveIncomingMessageToLocal(initialMessage);
          // Store for splash to consume — do NOT navigate yet.
          pendingInitialRoute = initialMessage.data;
          debugPrint('📌 Stored pending initial route: ${initialMessage.data}');
        }
      }).catchError((e) {
        debugPrint('⚠️ getInitialMessage error: $e');
      });

      // Handle background tap
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        debugPrint('🔔 Notification tapped (background): ${message.data}');
        saveIncomingMessageToLocal(message);
        _handleNavigationFromMessage(message, navigatorKey);
      });

      // Handle foreground message
      FirebaseMessaging.onMessage.listen((message) {
        debugPrint('🔔 Foreground message: ${message.notification?.title}');
        
        if (message.data['silent'] == 'true') {
          notifyListeners();
          return;
        }

        saveIncomingMessageToLocal(message);

        final notification = message.notification;
        final title = notification?.title ?? message.data['title'] ?? 'BOX BOX Notification';
        final body = notification?.body ?? message.data['body'] ?? '';

        if (!kIsWeb && title.isNotEmpty) {
          _localNotifications.show(
            id: message.messageId.hashCode,
            title: title,
            body: body,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'high_importance_channel',
                'High Importance Notifications',
                channelDescription: 'This channel is used for important notifications.',
                icon: '@mipmap/ic_launcher',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }
      });

      _messaging.onTokenRefresh.listen((newToken) {
        _sendTokenToBackend(newToken);
      });
    } catch (e) {
      debugPrint('⚠️ NotificationService init exception: $e');
    }
  }

  Future<void> registerToken() async {
    try {
      final token = await _messaging.getToken().timeout(const Duration(seconds: 5));
      if (token == null) return;
      debugPrint('📱 FCM Token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
      await _sendTokenToBackend(token);
    } catch (e) {
      debugPrint('⚠️ FCM token retrieval skipped: $e');
    }
  }

  /// Deregister the FCM token from the backend when the user signs out.
  /// This prevents notifications from being delivered to the old account's session.
  Future<void> deregisterToken({required String email}) async {
    try {
      final token = await _messaging.getToken().timeout(const Duration(seconds: 5));
      if (token == null) return;
      await http
          .post(
            Uri.parse('${ApiConfig.backendUrl}/api/users/deregister'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'fcmToken': token, 'email': email}),
          )
          .timeout(const Duration(seconds: 5));
      debugPrint('✅ FCM token deregistered from backend');
    } catch (e) {
      debugPrint('⚠️ FCM token deregistration skipped: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Read real app version — never hardcode
      String appVersion = '1.0.0';
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = info.version;
      } catch (_) {
        // Fallback if package_info_plus fails on some platforms
      }

      final payload = {
        'fcmToken': token,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
        'appVersion': appVersion,
      };
      if (user?.email != null && user!.email!.isNotEmpty) {
        payload['email'] = user.email!;
      }

      final response = await http
          .post(
            Uri.parse('${ApiConfig.backendUrl}/api/users/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        debugPrint('✅ FCM token & user details registered with backend');
      }
    } catch (e) {
      debugPrint('⚠️ Backend token registration unreachable: $e');
    }
  }

  /// Called by the splash screen after HomeScreen has mounted, to navigate
  /// to the deep-link destination from a cold-start notification tap.
  void handlePendingPayload(Map<String, dynamic> data) {
    _handleNavigationFromPayload(data, _navigatorKey!);
  }

  // Store navigator key for handlePendingPayload
  GlobalKey<NavigatorState>? _navigatorKey;

  void _handleNavigationFromMessage(
    RemoteMessage message,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    _navigatorKey = navigatorKey;
    _handleNavigationFromPayload(message.data, navigatorKey);
  }

  void _handleNavigationFromPayload(
    Map<String, dynamic> data,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    // ── Security: validate route against allowlist before navigating ──────────
    // Prevents malicious notifications from pushing arbitrary widgets.
    final rawRoute = data['route'] as String?;
    final newsId = data['newsId'] as String?;

    const allowedRoutes = {
      '/home', '/news', '/news/detail',
      '/schedule', '/race', '/standings', '/paddock',
    };

    final route = (rawRoute != null && allowedRoutes.contains(rawRoute))
        ? rawRoute
        : '/news'; // Default to news if route is unknown/invalid

    if (rawRoute != null && !allowedRoutes.contains(rawRoute)) {
      debugPrint('⚠️ Notification contained unknown route "$rawRoute" — defaulted to /news');
    }

    debugPrint('🧭 Navigating to route: $route, newsId: $newsId');

    Future.delayed(const Duration(milliseconds: 300), () {
      _navigateToRoute(route, navigatorKey, newsId: newsId);
    });
  }

  Future<void> _navigateToRoute(
    String route,
    GlobalKey<NavigatorState> navigatorKey, {
    String? newsId,
  }) async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    if (newsId != null) {
      // Show loading indicator
      showDialog(
        context: navigator.context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.red)),
      );

      try {
        final url = '${ApiConfig.backendUrl}/api/news/public/$newsId';
        final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));
        navigator.pop(); // Remove loading

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final newsModel = NewsModel.fromJson(data);
          navigator.push(
            MaterialPageRoute(builder: (_) => NewsDetailScreen(news: newsModel)),
          );
          return;
        }
      } catch (e) {
        navigator.pop(); // Remove loading on error
        debugPrint('Failed to fetch news article for deep link: $e');
      }
      
      // Fallback if failed
      navigator.push(
        MaterialPageRoute(builder: (_) => const NewsListScreen()),
      );
      return;
    }

    if (route == '/news' || route == '/news/detail') {
      navigator.push(
        MaterialPageRoute(builder: (_) => const NewsListScreen()),
      );
      return;
    }

    final routeToTabIndex = {
      '/home': 0,
      '/schedule': 1,
      '/race': 2,
      '/standings': 3,
      '/paddock': 4,
    };

    if (routeToTabIndex.containsKey(route)) {
      navigator.pushNamedAndRemoveUntil(
        '/home',
        (r) => false,
        arguments: {'tabIndex': routeToTabIndex[route]},
      );
    } else {
      navigator.push(
        MaterialPageRoute(builder: (_) => const NewsListScreen()),
      );
    }
  }
}
