import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global observer for all Riverpod providers.
/// Logs errors to the console in debug mode.
/// In production, this is where you would hook into Firebase Crashlytics.
base class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    debugPrint('🔴 [Provider Error] ${context.provider.name ?? context.provider.runtimeType}: $error');
    // TODO: In production, hook into Crashlytics here:
    // FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }
}
