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
    // Lowercase comparison — 'All' and 'all' both mean no filter
    final isAll = category == null || category.toLowerCase() == 'all';
    final query = isAll ? '' : '?category=$category';
    final url = '${ApiConfig.backendUrl}/api/news/public$query';
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> articles = data['articles'] ?? [];
      return articles.map<NewsModel>((json) => NewsModel.fromJson(json as Map<String, dynamic>)).toList();
    }
  } catch (e) {
    debugPrint('⚠️ News fetch skipped/failed: $e');
  }

  return [];
});
