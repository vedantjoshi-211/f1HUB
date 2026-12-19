import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/network/api_config.dart';
import '../models/notification_model.dart';

import '../services/notification_service.dart';

class NotificationNotifier extends AsyncNotifier<List<NotificationModel>> {
  @override
  FutureOr<List<NotificationModel>> build() async {
    // Listen for real-time FCM incoming notifications
    final fcmSub = NotificationService.onNotificationReceived.listen((_) {
      fetchNotifications(silent: true);
    });
    ref.onDispose(() => fcmSub.cancel());

    // Periodic silent auto-refresh every 15 seconds for backend push updates
    final pollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      fetchNotifications(silent: true);
    });
    ref.onDispose(() => pollTimer.cancel());

    return _fetchNotifications();
  }

  Future<List<NotificationModel>> _fetchNotifications() async {
    final List<NotificationModel> combinedNotifs = [];

    // 1. Fetch from SharedPreferences local storage (from incoming FCM)
    //    Keys are scoped by UID to prevent cross-account data leaks.
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? localJson = prefs.getString(NotificationService.prefKey('local_fcm_notifications'));
      if (localJson != null && localJson.isNotEmpty) {
        final List rawLocal = jsonDecode(localJson);
        for (var item in rawLocal) {
          if (item is Map<String, dynamic>) {
            combinedNotifs.add(NotificationModel.fromJson(item));
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error loading local FCM notifications: $e');
    }

    // 2. Fetch from backend API
    try {
      final url = '${ApiConfig.backendUrl}/api/notifications/public';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawNotifs = data['notifications'] ?? [];
        for (var json in rawNotifs) {
          final notif = NotificationModel.fromJson(json);
          // Avoid duplicate items
          if (!combinedNotifs.any((existing) => existing.id == notif.id || (existing.title == notif.title && existing.body == notif.body))) {
            combinedNotifs.add(notif);
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Backend notification fetch skipped/error: $e');
    }

    // 3. Apply read status from SharedPreferences (UID-scoped)
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Track the first time this user signed in on this device
      final firstInstallKey = NotificationService.prefKey('first_install_date');
      String? firstInstallStr = prefs.getString(firstInstallKey);
      if (firstInstallStr == null) {
        firstInstallStr = DateTime.now().toIso8601String();
        await prefs.setString(firstInstallKey, firstInstallStr);
      }
      final firstInstallDate = DateTime.parse(firstInstallStr);
      
      final user = FirebaseAuth.instance.currentUser;
      final accountCreationDate = user?.metadata.creationTime ?? firstInstallDate;

      // Filter out notifications sent before the account was created
      combinedNotifs.removeWhere((n) => n.createdAt.isBefore(accountCreationDate));

      final readIds = prefs.getStringList(NotificationService.prefKey('read_notifications')) ?? [];

      for (var n in combinedNotifs) {
        if (readIds.contains(n.id) || readIds.contains('${n.title}_${n.body}')) {
          n.isRead = true;
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error applying notification read status: $e');
    }

    // Sort newest first
    combinedNotifs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return combinedNotifs;
  }


  Future<void> fetchNotifications({bool silent = false}) async {
    if (!silent) {
      state = const AsyncValue.loading();
    }
    final notifs = await _fetchNotifications();
    state = AsyncValue.data(notifs);
  }

  Future<void> markAsRead(String id) async {
    final currentState = state.value;
    if (currentState == null) return;

    final updated = currentState.map((n) {
      if (n.id == id) {
        n.isRead = true;
      }
      return n;
    }).toList();

    state = AsyncValue.data(updated);

    try {
      final prefs = await SharedPreferences.getInstance();
      final readKey = NotificationService.prefKey('read_notifications');
      final readIds = prefs.getStringList(readKey) ?? [];
      if (!readIds.contains(id)) {
        readIds.add(id);
        await prefs.setStringList(readKey, readIds);
      }
    } catch (e) {
      debugPrint('⚠️ Error saving read status: $e');
    }
  }

  Future<void> markAllAsRead() async {
    final currentState = state.value;
    if (currentState == null || currentState.isEmpty) return;

    final updated = currentState.map((n) {
      n.isRead = true;
      return n;
    }).toList();

    state = AsyncValue.data(updated);

    try {
      final prefs = await SharedPreferences.getInstance();
      final readIds = currentState.map((n) => n.id).toList();
      await prefs.setStringList(NotificationService.prefKey('read_notifications'), readIds);
    } catch (e) {
      debugPrint('⚠️ Error saving mark all read status: $e');
    }
  }

  Future<void> clearAll() async {
    state = const AsyncValue.data([]);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(NotificationService.prefKey('local_fcm_notifications'));
    } catch (e) {
      debugPrint('⚠️ Error clearing notifications: $e');
    }
  }
}

final notificationProvider = AsyncNotifierProvider<NotificationNotifier, List<NotificationModel>>(() {
  return NotificationNotifier();
});

final unreadCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(notificationProvider).value ?? [];
  return notifs.where((n) => !n.isRead).length;
});
