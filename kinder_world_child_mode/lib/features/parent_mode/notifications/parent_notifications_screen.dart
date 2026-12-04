import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/widgets/app_state_widgets.dart';
import 'package:kinder_world/core/widgets/premium_section_upsell.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notification_entry.dart';
import 'package:kinder_world/features/parent_mode/notifications/parent_notification_service.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

class ParentNotificationsScreen extends ConsumerStatefulWidget {
  const ParentNotificationsScreen({super.key});

  @override
  ConsumerState<ParentNotificationsScreen> createState() =>
      _ParentNotificationsScreenState();
}

class _ParentNotificationsScreenState
    extends ConsumerState<ParentNotificationsScreen> {
  Future<List<ParentNotificationEntry>>? _notificationsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notificationsFuture ??= _fetchNotifications();
  }

  Future<List<ParentNotificationEntry>> _fetchNotifications() async {
    final parentId = ref.read(currentUserProvider)?.id;
    final l10n = AppLocalizations.of(context)!;
    if (parentId == null || parentId.isEmpty) return const [];
    return ref.read(parentNotificationServiceProvider).loadNotifications(
          parentId: parentId,
          l10n: l10n,
        );
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {
      _notificationsFuture = _fetchNotifications();
    });
    await _notificationsFuture!;
  }

  Future<void> _markAllRead(List<ParentNotificationEntry> entries) async {
    await ref.read(parentNotificationServiceProvider).markAllRead(entries);
    if (!mounted) return;
    setState(() {
      _notificationsFuture = _fetchNotifications();
    });
  }

  Future<void> _markRead(ParentNotificationEntry entry) async {
    await ref.read(parentNotificationServiceProvider).markRead(entry);
    if (!mounted) return;
    setState(() {
      _notificationsFuture = _fetchNotifications();
    });
  }

  String _formatTime(AppLocalizations l10n, DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    // Counted the Arabic way ("منذ ساعتين", "منذ 3 أيام"), not "25 min".
    if (diff.inMinutes < 1) return l10n.justNow;
    if (diff.inHours < 1) return l10n.minutesAgoCount(diff.inMinutes);
    if (diff.inHours < 24) return l10n.hoursAgoCount(diff.inHours);
    if (diff.inDays == 1) return l10n.yesterdayLabel;
    return l10n.daysAgoCount(diff.inDays);
  }

  /// Side padding that caps the reading width at 720 on wide screens.
  double _sidePadding(BuildContext context) => math.max(
        20.0,
        (MediaQuery.sizeOf(context).width - AppBreakpoints.contentMaxWidth) / 2,
      );

  Widget _buildRefreshableState(Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        _sidePadding(context),
        16,
        _sidePadding(context),
        24,
      ),
      children: [
        SizedBox(
          height: 320,
          child: child,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final plan = ref.watch(planInfoProvider).asData?.value ??
        PlanInfo.fromTier(PlanTier.free);
    final isSmartLocked = !plan.hasAiInsights;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: colors.onSurface,
          ),
          onPressed: () => context.appBack(fallback: '/parent/dashboard'),
        ),
        title: Text(
          l10n.notifications,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
            letterSpacing: -0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: colors.outlineVariant.withValuesCompat(alpha: 0.4),
          ),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ParentNotificationEntry>>(
          future: _notificationsFuture,
          builder: (context, snapshot) {
            final notifications =
                snapshot.data ?? const <ParentNotificationEntry>[];
            final hasUnread = notifications.any((entry) => !entry.isRead);
            final side = _sidePadding(context);
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 20, side, 0),
                  child: Column(
                    children: [
                      if (isSmartLocked)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: PremiumSectionUpsell(
                            title: l10n.recommendedForYou,
                            description: l10n.planAiInsightsPro,
                            buttonLabel: l10n.upgradeNow,
                            showBadge: true,
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.notificationsSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          // Offered only while something is still unread.
                          if (hasUnread)
                            TextButton.icon(
                              onPressed: () => _markAllRead(notifications),
                              icon:
                                  const Icon(Icons.done_all_rounded, size: 18),
                              label: Text(l10n.markAllRead),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: Builder(
                      builder: (context) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _buildRefreshableState(
                            const AppLoadingState.parent(
                              padding: EdgeInsets.all(24),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return _buildRefreshableState(
                            AppErrorState.parent(
                              message: snapshot.error.toString(),
                              onRetry: _refresh,
                            ),
                          );
                        }
                        if (notifications.isEmpty) {
                          return _buildRefreshableState(
                            AppEmptyState.parent(
                              icon: Icons.notifications_none_rounded,
                              title: l10n.noNotifications,
                              subtitle: l10n.allCaughtUp,
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: EdgeInsets.fromLTRB(side, 12, side, 24),
                          itemCount: notifications.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            return _NotificationCard(
                              notification: notification,
                              timeLabel:
                                  _formatTime(l10n, notification.createdAt),
                              onTap: () => _markRead(notification),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.timeLabel,
    required this.onTap,
  });

  final ParentNotificationEntry notification;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final unread = !notification.isRead;
    // Unread cards carry a light tint, a coloured edge and a dot by the
    // title; read cards are plain. No drop shadow, so a long list stays calm.
    return Material(
      color: unread
          ? colors.primary.withValuesCompat(alpha: 0.06)
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: unread
              ? colors.primary.withValuesCompat(alpha: 0.35)
              : colors.outlineVariant.withValuesCompat(alpha: 0.6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _getTypeColor(context, notification.type)
                      .withValuesCompat(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getTypeIcon(notification.type),
                  size: 22,
                  color: _getTypeColor(context, notification.type),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight:
                                  unread ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: unread
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight:
                                unread ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'LESSON_COMPLETED':
        return Icons.school_rounded;
      case 'STREAK_REACHED':
        return Icons.local_fire_department_rounded;
      case 'INACTIVITY_REMINDER':
        return Icons.schedule_rounded;
      case 'SCREEN_TIME_LIMIT':
        return Icons.timer_off_rounded;
      case 'SUPPORT_TICKET_UPDATE':
        return Icons.support_agent_rounded;
      case 'SUBSCRIPTION_UPDATED':
        return Icons.workspace_premium_rounded;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(BuildContext context, String type) {
    final parent = context.parentTheme;
    switch (type.toUpperCase()) {
      case 'LESSON_COMPLETED':
        return parent.info;
      case 'STREAK_REACHED':
        return parent.warning;
      case 'INACTIVITY_REMINDER':
        return parent.danger;
      case 'SCREEN_TIME_LIMIT':
        return parent.danger;
      case 'SUPPORT_TICKET_UPDATE':
        return parent.primary;
      case 'SUBSCRIPTION_UPDATED':
        return parent.reward;
      default:
        return parent.primary;
    }
  }
}
