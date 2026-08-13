import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../core/network/api_config.dart';
import '../models/news_model.dart';
import '../services/notification_service.dart';

/// Fetches news from the backend with retry logic to handle Render cold starts.
/// On Render free tier the server can sleep and needs up to 60s to wake up.
Future<List<NewsModel>> _fetchNews(String? category) async {
  // Lowercase comparison — 'All' and 'all' both mean no filter
  final isAll = category == null || category.toLowerCase() == 'all';
  final query = isAll ? '' : '?category=$category';
  final url = '${ApiConfig.backendUrl}/api/news/public$query';

  // Retry up to 3 times — necessary for Render free-tier cold starts (30-60s)
  const maxRetries = 3;
  const timeouts = [15, 30, 60]; // Seconds — increases each retry

  for (int attempt = 0; attempt < maxRetries; attempt++) {
    try {
      debugPrint('📰 News fetch attempt ${attempt + 1}/$maxRetries: $url');
      final response = await http
          .get(Uri.parse(url))
          .timeout(Duration(seconds: timeouts[attempt]));

      debugPrint('📰 News response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> articles = data['articles'] ?? [];
        return articles
            .map<NewsModel>(
                (json) => NewsModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 429) {
        // Rate limited — wait and retry
        debugPrint('⚠️ News rate limited (429), retrying...');
        await Future.delayed(Duration(seconds: 10 * (attempt + 1)));
        continue;
      } else {
        // Non-retryable server error
        throw Exception('Server error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('⚠️ News fetch attempt ${attempt + 1} failed: $e');
      if (attempt == maxRetries - 1) {
        // All retries exhausted — rethrow so UI shows error with retry button
        rethrow;
      }
      // Wait before next retry
      await Future.delayed(Duration(seconds: 3 * (attempt + 1)));
    }
  }
  return [];
}

final newsProvider =
    FutureProvider.family<List<NewsModel>, String?>((ref, category) async {
  // Auto-refresh news when a new notification (like a new article) arrives
  final sub = NotificationService.onNotificationReceived.listen((_) {
    ref.invalidateSelf();
  });
  ref.onDispose(() => sub.cancel());

  // Errors now propagate to UI so user sees a retry button instead of empty list
  return _fetchNews(category);
});
