import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../core/network/api_config.dart';
import '../models/news_model.dart';
import '../services/notification_service.dart';

final newsProvider = FutureProvider.family<List<NewsModel>, String?>((ref, category) async {
  // Auto-refresh news when a new notification (like a new article) arrives
  final sub = NotificationService.onNotificationReceived.listen((_) {
    ref.invalidateSelf();
  });
  ref.onDispose(() => sub.cancel());

  try {
    final query = category != null && category != 'All' ? '?category=$category' : '';
    final url = '${ApiConfig.backendUrl}/api/news/public$query';
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List articles = data['articles'] ?? [];
      return articles.map((json) => NewsModel.fromJson(json)).toList();
    }
  } catch (e) {
    debugPrint('⚠️ News fetch skipped/failed: $e');
  }

  return [];
});
