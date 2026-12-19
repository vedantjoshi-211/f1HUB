import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';

class NewsCard extends StatelessWidget {
  final NewsArticle article;
  final VoidCallback? onTap;
  final bool isFeatured;

  const NewsCard({
    super.key,
    required this.article,
    this.onTap,
    this.isFeatured = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isFeatured) return _buildFeaturedCard(context);
    return _buildStandardCard(context);
  }

  Widget _buildFeaturedCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A0000), Color(0xFF111111)],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(
              color: AppColors.f1Red.withOpacity(0.4), width: 1),
          boxShadow: AppShadows.cardShadow,
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned(
              right: -20,
              top: -20,
              child: Opacity(
                opacity: 0.05,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.f1Red,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (article.isBreaking)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('BREAKING',
                              style: AppTypography.liveLabel),
                        ),
                      if (article.isBreaking) const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundElevated,
                          borderRadius: BorderRadius.circular(4),
                          border:
                              Border.all(color: AppColors.border, width: 0.5),
                        ),
                        child: Text(
                          article.category,
                          style: AppTypography.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    article.title,
                    style: AppTypography.headlineMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        article.author,
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      Text('·',
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.textTertiary)),
                      const SizedBox(width: 8),
                      Text(
                        article.timeAgo,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStandardCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundElevated,
                      borderRadius: BorderRadius.circular(4),
                      border:
                          Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: Text(article.category,
                        style: AppTypography.labelSmall),
                  ),
                  const Spacer(),
                  Text(article.timeAgo, style: AppTypography.bodySmall),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                article.title,
                style: AppTypography.titleLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                article.subtitle,
                style: AppTypography.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Text(
                'By ${article.author}',
                style: AppTypography.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
