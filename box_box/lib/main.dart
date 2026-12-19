
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';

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

  // Production Error Boundaries
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
    // Optional: FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error: $error');
    // Optional: FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Initialize AdMob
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
    child: BoxBoxApp(),
  ));

  // Initialize FCM notification service in background
  NotificationService.instance.initialize(navigatorKey).catchError((e) {
    debugPrint('⚠️ NotificationService init warning: $e');
  });

}

class BoxBoxApp extends StatelessWidget {
  const BoxBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BOX BOX',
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
