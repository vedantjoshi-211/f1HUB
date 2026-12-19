import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../models/news_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class NewsCardWidget extends StatelessWidget {
  final NewsModel news;
  final VoidCallback onTap;

  const NewsCardWidget({super.key, required this.news, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: news.imageUrl!,
                    height: 130,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 130,
                      color: AppColors.backgroundElevated,
                      child: const Center(child: CircularProgressIndicator(color: AppColors.f1Red, strokeWidth: 2)),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 130,
                      color: AppColors.backgroundElevated,
                      child: const Center(child: Icon(Icons.newspaper, color: AppColors.textTertiary, size: 36)),
                    ),
                  )
                else
                  Container(
                    height: 130,
                    width: double.infinity,
                    color: AppColors.backgroundElevated,
                    child: const Center(child: Icon(Icons.newspaper, color: AppColors.textTertiary, size: 36)),
                  ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.f1Red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      news.category.toUpperCase(),
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          timeago.format(news.createdAt),
                          style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10),
                        ),
                        if (news.author != null && news.author!.isNotEmpty) ...[
                          const Spacer(),
                          Flexible(
                            child: Text(
                              news.author!,
                              style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      news.title,
                      style: AppTypography.titleMedium.copyWith(fontSize: 14, height: 1.3),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
