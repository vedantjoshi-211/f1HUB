import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../models/news_model.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsModel news;

  const NewsDetailScreen({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.backgroundPrimary,
            expandedHeight: 250,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {
                  Share.share(
                    '${news.title}\n\n'
                    'Read more on BOX BOX — your ultimate motorsport companion app!\n\n'
                    '📱 Download BOX BOX on Android:\n'
                    'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: news.imageUrl != null && news.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: news.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: AppColors.divider),
                      errorWidget: (context, url, error) => Container(color: AppColors.divider, child: const Icon(Icons.image_not_supported)),
                    )
                  : Container(color: AppColors.divider, child: const Icon(Icons.article, size: 50)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.f1Red.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                        child: Text(news.category.toUpperCase(), style: AppTypography.labelSmall.copyWith(color: AppColors.f1Red)),
                      ),
                      const Spacer(),
                      Text(timeago.format(news.createdAt), style: const TextStyle(color: AppColors.textTertiary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(news.title, style: AppTypography.displayMedium.copyWith(fontSize: 24, height: 1.2)),
                  const SizedBox(height: 12),
                  if (news.author != null && news.author!.isNotEmpty)
                    Text('By ${news.author}', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  if (news.summary.isNotEmpty) ...[
                    Text(news.summary, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    news.body,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
