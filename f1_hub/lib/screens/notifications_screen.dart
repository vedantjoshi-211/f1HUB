import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../providers/notification_provider.dart';
import 'news/news_list_screen.dart';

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
          title: Text('NOTIFICATIONS', style: AppTypography.displayMedium),
          actions: [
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
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final n = filtered[index];
              return InkWell(
                onTap: () {
                  // Mark as read
                  ref.read(notificationProvider.notifier).markAsRead(n.id);

                  // Handle Navigation
                  final route = n.navigationRoute;
                  if (route != null) {
                    if (route == '/news' || route == '/news/detail' || n.type == 'news') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NewsListScreen()),
                      );
                    }
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: n.isRead ? AppColors.backgroundCard : AppColors.backgroundElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: n.isRead ? AppColors.divider : AppColors.f1Red.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: n.isRead
                              ? AppColors.divider.withValues(alpha: 0.3)
                              : AppColors.f1Red.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          n.isRead ? Icons.notifications_none : Icons.notifications_active,
                          color: n.isRead ? AppColors.textTertiary : AppColors.f1Red,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(left: 8),
                                    decoration: const BoxDecoration(
                                      color: AppColors.f1Red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              n.body,
                              style: AppTypography.bodySmall.copyWith(
                                color: n.isRead ? AppColors.textTertiary : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 10, color: AppColors.textTertiary),
                                const SizedBox(width: 4),
                                Text(
                                  timeago.format(n.createdAt),
                                  style: const TextStyle(color: AppColors.textTertiary, fontSize: 10),
                                ),
                                if (n.type == 'news') ...[
                                  const Spacer(),
                                  const Text(
                                    'TAP TO READ ARTICLE ›',
                                    style: TextStyle(color: AppColors.f1Red, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
