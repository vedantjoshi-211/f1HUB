// =============================================================================
// BOX BOX — In-App Update Service
// =============================================================================
// Checks for available updates on Google Play and prompts the user.
// Uses "immediate" mode for critical updates and "flexible" mode otherwise.
// Safe to call multiple times — only prompts if an update is available.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class InAppUpdateService {
  InAppUpdateService._();
  static final instance = InAppUpdateService._();

  /// Call once after the home screen is mounted.
  /// Silently fails on non-Play-Store builds (debug/local) so development is unaffected.
  Future<void> checkForUpdate(BuildContext context) async {
    // Capture the messenger BEFORE any awaits to satisfy use_build_context_synchronously
    final messenger = ScaffoldMessenger.of(context);

    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        // Immediate update — blocks the user until update is installed.
        // Use for critical fixes. For non-critical, use flexible.
        if (info.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        } else if (info.flexibleUpdateAllowed) {
          await _doFlexibleUpdate(messenger);
        }
      }
    } catch (e) {
      // Gracefully ignore: happens in debug builds, sideloaded APKs,
      // or when Play Store is unavailable. Never crash the app.
      debugPrint('ℹ️ InAppUpdate: $e');
    }
  }

  Future<void> _doFlexibleUpdate(ScaffoldMessengerState messenger) async {
    await InAppUpdate.startFlexibleUpdate();

    // Notify the user and let them install when ready.
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1A1A1A),
        duration: const Duration(seconds: 8),
        content: const Text(
          '🏎 A new version of BOX BOX is ready to install!',
          style: TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'INSTALL NOW',
          textColor: const Color(0xFFE8002D),
          onPressed: () async {
            try {
              await InAppUpdate.completeFlexibleUpdate();
            } catch (_) {}
          },
        ),
      ),
    );
  }
}
