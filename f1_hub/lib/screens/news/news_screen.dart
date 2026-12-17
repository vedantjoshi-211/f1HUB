import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';
import '../../widgets/common/f1_app_bar.dart';
import '../../widgets/news/news_card.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final List<String> _categories = [
    'ALL', 'BREAKING', 'RACE', 'TEAM NEWS', 'TECHNICAL', 'DRIVER'
  ];
  int _selectedCategory = 0;

  List<NewsArticle> get _filteredNews {
    if (_selectedCategory == 0) return DummyData.news;
    final cat = _categories[_selectedCategory];
    if (cat == 'BREAKING') {
      return DummyData.news.where((n) => n.isBreaking).toList();
    }
    return DummyData.news.where((n) => n.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: F1AppBar(title: 'News'),
      body: Column(
        children: [
          // Category filter chips
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final selected = _selectedCategory == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.f1Red.withOpacity(0.15)
                          : AppColors.backgroundCard,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusCircular),
                      border: Border.all(
                        color: selected ? AppColors.f1Red : AppColors.border,
                        width: selected ? 1.0 : 0.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _categories[i],
                        style: AppTypography.labelMedium.copyWith(
                          color: selected
                              ? AppColors.f1Red
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(height: 1, color: AppColors.divider),

          // News list
          Expanded(
            child: _filteredNews.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    itemCount: _filteredNews.length,
                    itemBuilder: (context, index) {
                      final article = _filteredNews[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: NewsCard(
                          article: article,
                          isFeatured: index == 0 && _selectedCategory == 0,
                          onTap: () => _navigateToDetail(context, article),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.article_outlined,
              size: 48, color: AppColors.textTertiary),
          const SizedBox(height: 12),
          Text('No articles in this category',
              style: AppTypography.bodyMedium),
        ],
      ),
    );
  }

  void _navigateToDetail(BuildContext context, NewsArticle article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewsDetailScreen(article: article),
      ),
    );
  }
}

// =============================================================================
// NEWS DETAIL SCREEN
// =============================================================================

class NewsDetailScreen extends StatelessWidget {
  final NewsArticle article;

  const NewsDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: CustomScrollView(
        slivers: [
          // App bar
          SliverAppBar(
            backgroundColor: AppColors.backgroundPrimary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back,
                  color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    color: AppColors.textSecondary),
                onPressed: () {
                  Share.share(
                    '${article.title}\n\n'
                    'Read more on BOX BOX — your ultimate motorsport companion app!\n\n'
                    '📱 Download BOX BOX on Android:\n'
                    'https://play.google.com/store/apps/details?id=com.vedant.boxbox',
                  );
                },
              ),
            ],
            pinned: true,
          ),

          // Article content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip
                  Row(
                    children: [
                      if (article.isBreaking)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child:
                              Text('BREAKING', style: AppTypography.liveLabel),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundElevated,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: AppColors.border, width: 0.5),
                        ),
                        child: Text(article.category,
                            style: AppTypography.labelSmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(article.title, style: AppTypography.headlineLarge),
                  const SizedBox(height: 12),

                  // Subtitle
                  Text(
                    article.subtitle,
                    style: AppTypography.bodyLarge
                        .copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 16),

                  // Author / time
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.f1Red.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.f1Red.withOpacity(0.3)),
                        ),
                        child: Center(
                          child: Text(
                            article.author[0],
                            style: AppTypography.titleMedium
                                .copyWith(color: AppColors.f1Red),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(article.author,
                              style: AppTypography.titleSmall
                                  .copyWith(color: AppColors.textPrimary)),
                          Text(article.timeAgo,
                              style: AppTypography.bodySmall),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Container(height: 1, color: AppColors.divider),
                  const SizedBox(height: 20),

                  // Body
                  Text(
                    article.body,
                    style:
                        AppTypography.bodyLarge.copyWith(height: 1.8),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
