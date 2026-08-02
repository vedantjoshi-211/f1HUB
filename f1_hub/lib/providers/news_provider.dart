import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../core/network/api_config.dart';
import '../models/news_model.dart';

final List<NewsModel> fallbackNews = [
  NewsModel(
    id: 'f1_news_1',
    title: 'Hamilton Prepares for Historic Debut with Ferrari in 2025',
    summary: 'Seven-time world champion Lewis Hamilton readies for his groundbreaking move to Scuderia Ferrari for the upcoming 2025 F1 Season.',
    body: 'Lewis Hamilton has officially begun preparations for what is set to be one of the most talked-about driver transitions in Formula 1 history. The 39-year-old Briton is set to partner Charles Leclerc at Scuderia Ferrari starting from the 2025 championship.\n\nTeam Principal Frédéric Vasseur stated that the atmosphere at Maranello is at an all-time high as engineering teams prepare for major aerodynamic updates.',
    imageUrl: 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=800&q=80',
    category: 'Driver',
    author: 'F1 Official Desk',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  NewsModel(
    id: 'f1_news_2',
    title: 'Red Bull Unveils Technical Upgrades Ahead of Upcoming Grand Prix',
    summary: 'Milton Keynes squad introduces refined sidepod airflow channels and floor modifications to regain dominance.',
    body: 'Red Bull Racing has revealed significant aerodynamic revisions aimed at stabilizing cornering balance. Chief Technical Officer Adrian Newey noted that the team focused on maximizing high-speed downforce efficiency.\n\nCompetitors McLaren and Mercedes will be watching closely as FP1 testing gets underway.',
    imageUrl: 'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=800&q=80',
    category: 'Race',
    author: 'Tech Analysis',
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
  ),
  NewsModel(
    id: 'f1_news_3',
    title: 'McLaren Pushes Aerodynamic Upgrades for Championship Battle',
    summary: 'Norris and Piastri target double podium finishes after strong qualifying telemetry results.',
    body: 'McLaren F1 Team enters the race weekend with high confidence after mid-season development packages yielded strong wind-tunnel correlation.\n\nLando Norris highlighted that balance in medium-speed corners feels sharper than ever before.',
    imageUrl: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80',
    category: 'Team',
    author: 'Paddock Report',
    createdAt: DateTime.now().subtract(const Duration(hours: 12)),
  ),
];

final newsProvider = FutureProvider.family<List<NewsModel>, String?>((ref, category) async {
  try {
    final query = category != null && category != 'All' ? '?category=$category' : '';
    final url = '${ApiConfig.backendUrl}/api/news/public$query';
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List articles = data['articles'] ?? [];
      final parsed = articles.map((json) => NewsModel.fromJson(json)).toList();

      if (parsed.isNotEmpty) {
        return parsed;
      }
    }
  } catch (e) {
    debugPrint('⚠️ News fetch skipped/failed: $e');
  }

  // Filter fallback news by category if requested
  if (category != null && category != 'All') {
    final filtered = fallbackNews.where((n) => n.category.toLowerCase() == category.toLowerCase()).toList();
    return filtered.isNotEmpty ? filtered : fallbackNews;
  }

  return fallbackNews;
});
