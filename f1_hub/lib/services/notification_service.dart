// =============================================================================
// F1 HUB — Notification Service
// =============================================================================
// Handles Firebase Cloud Messaging (FCM):
//  - Token registration with admin backend
//  - Subscribes device to 'all_users' topic for broadcasts
//  - Local notification storage & deep link navigation
// =============================================================================

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/network/api_config.dart';
import '../screens/news/news_list_screen.dart';

// ─── Background message handler (must be top-level function) ─────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('🔔 FCM Background message: ${message.messageId}');
  await NotificationService.saveIncomingMessageToLocal(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  /// Save incoming FCM message to SharedPreferences so it shows in the app notification center
  static Future<void> saveIncomingMessageToLocal(RemoteMessage message) async {
    try {
      final title = message.notification?.title ?? message.data['title'] ?? 'F1 HUB Notification';
      final body = message.notification?.body ?? message.data['body'] ?? '';
      if (title.isEmpty && body.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final String? existingJson = prefs.getString('local_fcm_notifications');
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

      await prefs.setString('local_fcm_notifications', jsonEncode(list));
      debugPrint('📥 Saved incoming notification to local storage: $title');
    } catch (e) {
      debugPrint('⚠️ Error saving FCM message to local: $e');
    }
  }

  /// Initialize FCM — called asynchronously after runApp()
  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    try {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      try {
        final settings = await _messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          announcement: false,
          carPlay: false,
        ).timeout(const Duration(seconds: 5));

        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          debugPrint('✅ FCM permission granted');
        }
      } catch (e) {
        debugPrint('⚠️ FCM requestPermission error: $e');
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

      _registerToken();

      // Handle terminated launch
      _messaging.getInitialMessage().then((initialMessage) {
        if (initialMessage != null) {
          saveIncomingMessageToLocal(initialMessage);
          _handleNavigationFromMessage(initialMessage, navigatorKey);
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
        saveIncomingMessageToLocal(message);

        final notification = message.notification;
        final title = notification?.title ?? message.data['title'] ?? 'F1 HUB Notification';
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

  Future<void> _registerToken() async {
    try {
      final token = await _messaging.getToken().timeout(const Duration(seconds: 5));
      if (token == null) return;
      debugPrint('📱 FCM Token: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
      await _sendTokenToBackend(token);
    } catch (e) {
      debugPrint('⚠️ FCM token retrieval skipped: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.backendUrl}/api/users/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'fcmToken': token,
              'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
              'appVersion': '1.0.0',
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        debugPrint('✅ FCM token registered with backend');
      }
    } catch (e) {
      debugPrint('⚠️ Backend token registration unreachable: $e');
    }
  }

  void _handleNavigationFromMessage(
    RemoteMessage message,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    _handleNavigationFromPayload(message.data, navigatorKey);
  }

  void _handleNavigationFromPayload(
    Map<String, dynamic> data,
    GlobalKey<NavigatorState> navigatorKey,
  ) {
    final route = data['route'] as String?;
    final newsId = data['newsId'] as String?;

    debugPrint('🧭 Navigating to route: $route, newsId: $newsId');

    Future.delayed(const Duration(milliseconds: 300), () {
      _navigateToRoute(route ?? '/news', navigatorKey, newsId: newsId);
    });
  }

  void _navigateToRoute(
    String route,
    GlobalKey<NavigatorState> navigatorKey, {
    String? newsId,
  }) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    if (route == '/news' || route == '/news/detail' || newsId != null) {
      // If newsId is present, try to push NewsListScreen first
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
      '/drivers': 4,
    };

    if (routeToTabIndex.containsKey(route)) {
      navigator.pushNamedAndRemoveUntil(
        '/home',
        (route) => false,
        arguments: {'tabIndex': routeToTabIndex[route]},
      );
    } else {
      navigator.push(
        MaterialPageRoute(builder: (_) => const NewsListScreen()),
      );
    }
  }
}
