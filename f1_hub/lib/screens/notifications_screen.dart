import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../providers/notification_provider.dart';
import '../../providers/news_provider.dart';
import '../models/news_model.dart';
import 'news/news_list_screen.dart';
import 'news/news_detail_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadCountProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.backgroundPrimary,
          elevation: 0,
          title: Text('NOTIFICATIONS', style: AppTypography.displayMedium),
          actions: [
            if (unreadCount > 0)
              IconButton(
                tooltip: 'Mark All as Read',
                icon: const Icon(Icons.done_all, color: AppColors.f1Red),
                onPressed: () {
                  ref.read(notificationProvider.notifier).markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All notifications marked as read'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            IconButton(
              tooltip: 'Clear All',
              icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.textSecondary),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.backgroundCard,
                    title: const Text('Clear Notifications', style: TextStyle(color: Colors.white)),
                    content: const Text('Remove all saved notifications?', style: TextStyle(color: AppColors.textSecondary)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel', style: TextStyle(color: AppColors.textTertiary)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Clear', style: TextStyle(color: AppColors.f1Red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  ref.read(notificationProvider.notifier).clearAll();
                }
              },
            ),
          ],
          bottom: TabBar(
            indicatorColor: AppColors.f1Red,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textTertiary,
            indicatorWeight: 3,
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('UNREAD'),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.f1Red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'ALL'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(context, ref, unreadOnly: true),
            _buildList(context, ref, unreadOnly: false),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, {required bool unreadOnly}) {
    final state = ref.watch(notificationProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(notificationProvider.notifier).fetchNotifications();
      },
      color: AppColors.f1Red,
      child: state.when(
        data: (notifs) {
          final filtered = unreadOnly ? notifs.where((n) => !n.isRead).toList() : notifs;

          if (filtered.isEmpty) {
            return ListView(
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        unreadOnly ? Icons.notifications_off_outlined : Icons.notifications_none,
                        size: 64,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        unreadOnly ? 'No unread notifications' : 'No notifications yet',
                        style: const TextStyle(color: AppColors.textTertiary, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final n = filtered[index];
              final isNews = n.type == 'news' || (n.navigationRoute != null && n.navigationRoute!.contains('/news'));

              return Container(
                decoration: BoxDecoration(
                  color: n.isRead ? AppColors.backgroundCard : const Color(0xFF1B1414),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: n.isRead ? AppColors.divider : AppColors.f1Red.withOpacity(0.5),
                    width: n.isRead ? 1 : 1.5,
                  ),
                  boxShadow: n.isRead
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.f1Red.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          )
                        ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row: Icon, Category Badge, Time ago
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isNews
                                ? AppColors.f1Red.withOpacity(0.2)
                                : Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            isNews ? Icons.newspaper : Icons.notifications_active_outlined,
                            color: isNews ? AppColors.f1Red : AppColors.textSecondary,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isNews ? AppColors.f1Red.withOpacity(0.15) : AppColors.divider,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isNews ? 'NEWS ARTICLE' : 'NOTIFICATION',
                            style: AppTypography.labelSmall.copyWith(
                              color: isNews ? AppColors.f1Red : AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 12, color: AppColors.textTertiary),
                            const SizedBox(width: 4),
                            Text(
                              timeago.format(n.createdAt),
                              style: const TextStyle(color: AppColors.textTertiary, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(
                      n.title,
                      style: AppTypography.titleMedium.copyWith(
                        fontSize: 16,
                        fontWeight: n.isRead ? FontWeight.w600 : FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Body
                    Text(
                      n.body,
                      style: AppTypography.bodySmall.copyWith(
                        color: n.isRead ? AppColors.textTertiary : AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Actions Row: VIEW Button & Mark as Read Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (isNews)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.f1Red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 2,
                            ),
                            icon: const Icon(Icons.menu_book, size: 15),
                            label: const Text(
                              'VIEW ARTICLE',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                            ),
                            onPressed: () {
                              ref.read(notificationProvider.notifier).markAsRead(n.id);

                              // Check if we can find the matching news in newsProvider
                              final allArticles = ref.read(newsProvider('All')).value ?? [];
                              NewsModel? match;
                              for (final art in allArticles) {
                                if (art.title.toLowerCase().contains(n.title.toLowerCase()) ||
                                    n.title.toLowerCase().contains(art.title.toLowerCase())) {
                                  match = art;
                                  break;
                                }
                              }

                              if (match != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => NewsDetailScreen(news: match!)),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const NewsListScreen()),
                                );
                              }
                            },
                          )
                        else
                          const SizedBox(),

                        if (!n.isRead)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              side: const BorderSide(color: AppColors.divider),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.check_circle_outline, size: 14, color: AppColors.textSecondary),
                            label: const Text(
                              'Mark as Read',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                            onPressed: () {
                              ref.read(notificationProvider.notifier).markAsRead(n.id);
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.f1Red)),
        error: (e, _) => ListView(
          children: [
            const SizedBox(height: 100),
            Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.f1Red))),
          ],
        ),
      ),
    );
  }
}
