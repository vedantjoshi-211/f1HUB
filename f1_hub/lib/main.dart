import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'core/theme/app_theme.dart';
import 'core/network/api_config.dart';
import 'core/utils/riverpod_observer.dart';
import 'firebase_options.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'screens/splash/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/notification_service.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Global navigator key — used by NotificationService for deep link navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('⚠️ Firebase init error: $e');
  }

  // Initialize AdMob with test device configuration
  // To get your device's test ID: run the app and look for
  // "Use RequestConfiguration.Builder().setTestDeviceIds..." in the debug console.
  // Then replace the placeholder below with your actual device ID.
  MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(
      testDeviceIds: [
        '43850B9E5CC34C8828A3F0D7B77B65A2',
        // Add your physical device's AdMob test device ID here.
        // Run the app once, check logcat for "Use RequestConfiguration.Builder().setTestDeviceIds"
        // and copy the ID shown there (e.g. 'ABCDEF1234567890ABCDEF1234567890').
      ],
    ),
  );
  MobileAds.instance.initialize();

  // Lock to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent system bars
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlayStyle);

  // Mount UI immediately (prevents black screen on startup)
  runApp(const ProviderScope(
    observers: [AppProviderObserver()],
    child: F1HubApp(),
  ));

  // Initialize FCM notification service in background
  NotificationService.instance.initialize(navigatorKey).catchError((e) {
    debugPrint('⚠️ NotificationService init warning: $e');
  });

  // Keep Render backend alive — ping /api/health every 10 minutes
  // Render free tier sleeps after 15 min inactivity; this prevents cold starts
  _startBackendKeepAlive();
}

void _startBackendKeepAlive() {
  Timer.periodic(const Duration(minutes: 10), (_) async {
    try {
      await http
          .get(Uri.parse('${ApiConfig.backendUrl}/api/health'))
          .timeout(const Duration(seconds: 10));
      debugPrint('✅ Backend keep-alive ping sent');
    } catch (e) {
      debugPrint('⚠️ Backend keep-alive ping failed: $e');
    }
  });
}

class F1HubApp extends StatelessWidget {
  const F1HubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'F1 HUB',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      navigatorKey: navigatorKey,
      // Named routes for deep link navigation from notifications
      routes: {
        '/home': (context) => const HomeScreen(),
      },
      home: const SplashScreen(),
    );
  }
}
