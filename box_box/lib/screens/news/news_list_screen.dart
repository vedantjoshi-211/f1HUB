import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../models/news_model.dart';
import '../../providers/news_provider.dart';
import '../../widgets/banner_ad_widget.dart';
import 'news_detail_screen.dart';

class NewsListScreen extends ConsumerStatefulWidget {
  const NewsListScreen({super.key});

  @override
  ConsumerState<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends ConsumerState<NewsListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final List<String> _categories = ['All', 'Race', 'Driver', 'Team', 'General'];
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final newsAsync = ref.watch(newsProvider(_selectedCategory));

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search F1 news...',
                  hintStyle: TextStyle(color: AppColors.textTertiary),
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.toLowerCase();
                  });
                },
              )
            : Text('F1 NEWS', style: AppTypography.displayMedium),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: AppColors.textSecondary),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryChips(),
          Expanded(
            child: newsAsync.when(
              data: (articles) {
                var filtered = articles;
                if (_searchQuery.isNotEmpty) {
                  filtered = articles.where((a) {
                    return a.title.toLowerCase().contains(_searchQuery) ||
                        a.summary.toLowerCase().contains(_searchQuery) ||
                        a.body.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => ref.refresh(newsProvider(_selectedCategory)),
                    color: AppColors.f1Red,
                    child: ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.newspaper_outlined, size: 64, color: AppColors.textTertiary),
                              SizedBox(height: 16),
                              Text('No news articles found', style: TextStyle(color: AppColors.textTertiary, fontSize: 16)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.refresh(newsProvider(_selectedCategory)),
                  color: AppColors.f1Red,
                  child: _buildNewsList(filtered),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
              error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.f1Red))),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the news list with a banner ad injected after every 2 articles.
  /// Pattern: article, article, AD, article, article, AD, ...
  Widget _buildNewsList(List<NewsModel> articles) {
    // Total items = articles + one ad slot for every 2 articles
    final adSlotCount = articles.length ~/ 2;
    final totalItems = articles.length + adSlotCount;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        // Every 3rd item (0-indexed positions 2, 5, 8...) is an ad
        final isAdSlot = (index + 1) % 3 == 0;
        if (isAdSlot) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(child: const BannerAdWidget()),
          );
        }
        // Map virtual index to article index
        final adsBefore = index ~/ 3;
        final articleIndex = index - adsBefore;
        if (articleIndex >= articles.length) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildListTile(articles[articleIndex]),
        );
      },
    );
  }

  Widget _buildCategoryChips() {

    return SizedBox(
      height: 56,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return ChoiceChip(
            label: Text(cat),
            selected: isSelected,
            onSelected: (val) {
              if (val) setState(() => _selectedCategory = cat);
            },
            selectedColor: AppColors.f1Red,
            backgroundColor: AppColors.backgroundCard,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            side: BorderSide(
              color: isSelected ? AppColors.f1Red : AppColors.divider,
            ),
          );
        },
      ),
    );
  }

  Widget _buildListTile(NewsModel news) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(news: news)));
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: news.imageUrl!,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColors.backgroundElevated, width: 110, height: 110),
                errorWidget: (context, url, error) => Container(color: AppColors.backgroundElevated, width: 110, height: 110, child: const Icon(Icons.newspaper, color: AppColors.textTertiary)),
              )
            else
              Container(width: 110, height: 110, color: AppColors.backgroundElevated, child: const Icon(Icons.newspaper, color: AppColors.textTertiary)),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.f1Red.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            news.category.toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(color: AppColors.f1Red, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          timeago.format(news.createdAt),
                          style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      news.title,
                      style: AppTypography.titleMedium.copyWith(fontSize: 14, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    if (news.summary.isNotEmpty)
                      Text(
                        news.summary,
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary, fontSize: 11),
                        maxLines: 1,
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
