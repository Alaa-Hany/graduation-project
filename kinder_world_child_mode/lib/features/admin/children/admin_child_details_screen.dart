import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_child_record.dart';
import 'package:kinder_world/core/models/admin_management_activity.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/children/admin_child_badges.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminChildDetailsScreen extends ConsumerStatefulWidget {
  const AdminChildDetailsScreen({
    super.key,
    required this.childId,
  });

  final int childId;

  @override
  ConsumerState<AdminChildDetailsScreen> createState() =>
      _AdminChildDetailsScreenState();
}

class _AdminChildDetailsScreenState
    extends ConsumerState<AdminChildDetailsScreen> {
  AdminChildRecord? _child;
  AdminChildProgressDetails? _progress;
  AdminChildActivityLog? _activityLog;
  AdminChildAiBuddySummary? _aiBuddySummary;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AdminChildDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.childId != widget.childId) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(adminManagementRepositoryProvider);
      final results = await Future.wait<Object?>([
        repo.fetchChildDetail(widget.childId),
        repo.fetchChildProgress(widget.childId),
        repo.fetchChildActivityLog(widget.childId),
        repo.fetchChildAiBuddySummary(widget.childId),
      ]);
      if (!mounted) return;
      setState(() {
        _child = results[0] as AdminChildRecord;
        _progress = results[1] as AdminChildProgressDetails;
        _activityLog = results[2] as AdminChildActivityLog;
        _aiBuddySummary = results[3] as AdminChildAiBuddySummary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// Days since the profile was made: the API's count when it sends one,
  /// else worked out from created_at.
  int? _daysSinceCreated(AdminChildRecord child) {
    final sent = _progress?.summary.daysSinceProfileCreated ?? 0;
    if (sent > 0) return sent;
    final created = DateTime.tryParse(child.createdAt ?? '');
    if (created == null) return null;
    return DateTime.now().difference(created).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.children.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }
    if (_loading) {
      return const AdminLoadingState(padding: EdgeInsets.all(24));
    }
    if (_error != null || _child == null) {
      return AdminErrorState(
        message: _error ?? l10n.unexpectedError,
        onRetry: _load,
      );
    }

    final child = _child!;
    final ai = _aiBuddySummary;
    final metrics = ai?.usageMetrics;
    final days = _daysSinceCreated(child);
    // The activity log is the full trail; progress repeats its latest rows.
    final entries = _activityLog?.entries ?? const <AdminChildActivityEntry>[];
    final auditCount = _progress?.summary.auditEvents ?? 0;
    final milestones = _progress?.milestones ?? const <AdminChildMilestone>[];

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = constraints.maxWidth < 760 ? 16.0 : 24.0;
        final inner = (constraints.maxWidth - pad * 2).clamp(0.0, 1100.0);
        final statColumns = inner >= 760 ? 4 : 2;
        final statWidth = (inner - 12 * (statColumns - 1)) / statColumns;
        final twoUp = inner >= 900;
        final halfWidth = twoUp ? (inner - 16) / 2 : inner;

        return SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileCard(child: child),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatTile(
                        width: statWidth,
                        icon: Icons.event_available_rounded,
                        label: l10n.adminChildrenProgressDaysMetric,
                        value: days == null ? l10n.notAvailable : '$days',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.forum_outlined,
                        label: l10n.adminChildrenAiSessions,
                        value: '${metrics?.sessionsCount ?? 0}',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.chat_bubble_outline_rounded,
                        label: l10n.adminChildrenAiMessages,
                        value: '${metrics?.messagesCount ?? 0}',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.history_rounded,
                        label: l10n.adminChildrenProgressEventsMetric,
                        value:
                            '${auditCount > 0 ? auditCount : entries.length}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _SectionCard(
                        width: halfWidth,
                        icon: Icons.smart_toy_outlined,
                        title: l10n.aiBuddy,
                        child: _AiBuddySection(summary: ai),
                      ),
                      _SectionCard(
                        width: halfWidth,
                        icon: Icons.history_rounded,
                        title: l10n.adminChildrenActivitySection,
                        child: entries.isEmpty
                            ? _EmptyLine(l10n.adminChildrenNoActivity)
                            : Column(
                                children: [
                                  for (final entry in entries)
                                    _ActivityRow(entry: entry),
                                ],
                              ),
                      ),
                    ],
                  ),
                  // The API doesn't send milestones today; show them only if
                  // it ever does.
                  if (milestones.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionCard(
                      icon: Icons.flag_outlined,
                      title: l10n.adminChildrenMilestonesSection,
                      child: Column(
                        children: [
                          for (final entry in milestones)
                            _FeedRow(
                              title: entry.title.isEmpty
                                  ? l10n.notAvailable
                                  : entry.title,
                              date: entry.timestamp,
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: pad),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Who this is at a glance: avatar, name, parent, then status, age,
/// birthday and join date as pills.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.child});

  final AdminChildRecord child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final hasName = child.name.trim().isNotEmpty;
    final email = adminChildParentEmail(child);
    final muted = colorScheme.onSurface.withValuesCompat(alpha: 0.6);

    Widget pill(IconData icon, String label) => AdminUserPill(
          icon: icon,
          label: label,
          foreground: colorScheme.onSurfaceVariant,
          background: colorScheme.surfaceContainerHighest,
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AdminChildAvatar(name: child.name, radius: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasName ? child.name : l10n.notAvailable,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.family_restroom_rounded,
                            size: 16,
                            color: muted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              adminChildParentLabel(child, l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      if (email != null)
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign: rtl ? TextAlign.right : TextAlign.left,
                          style:
                              theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                AdminUserStatusPill(isActive: child.isActive),
                if (child.age != null)
                  pill(
                    Icons.cake_outlined,
                    '${l10n.adminChildrenAgeColumn} ${child.age}',
                  ),
                if (child.dateOfBirth != null)
                  pill(
                    Icons.child_friendly_outlined,
                    '${l10n.adminChildrenBirthDate}: '
                    '${adminDateLabel(context, child.dateOfBirth!, withTime: false)}',
                  ),
                if (child.createdAt != null)
                  pill(
                    Icons.event_rounded,
                    l10n.adminUsersJoined(
                      adminDateLabel(context, child.createdAt!,
                          withTime: false),
                    ),
                  ),
                pill(Icons.tag_rounded, '${l10n.labelId} ${child.id}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The parent's summary, how the buddy handled messages, and recent flags.
class _AiBuddySection extends StatelessWidget {
  const _AiBuddySection({required this.summary});

  final AdminChildAiBuddySummary? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final s = summary;
    final metrics = s?.usageMetrics;
    if (s == null || metrics == null || metrics.sessionsCount == 0) {
      return _EmptyLine(l10n.adminChildrenAiNoSummary);
    }
    final muted = colorScheme.onSurface.withValuesCompat(alpha: 0.6);
    final redirectColor = theme.brightness == Brightness.dark
        ? const Color(0xFFFFC24D)
        : const Color(0xFF8A5A00);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.parentSummary.trim().isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValuesCompat(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(s.parentSummary, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: 14),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _CountPill(
              icon: Icons.check_circle_outline_rounded,
              label: l10n.adminChildrenAiAllowed,
              count: metrics.allowedCount,
              color: colorScheme.primary,
            ),
            _CountPill(
              icon: Icons.alt_route_rounded,
              label: l10n.adminChildrenAiRedirected,
              count: metrics.safeRedirectCount,
              color: redirectColor,
            ),
            _CountPill(
              icon: Icons.block_rounded,
              label: l10n.adminChildrenAiRefused,
              count: metrics.refusalCount,
              color: colorScheme.error,
            ),
          ],
        ),
        if (metrics.lastSessionAt != null) ...[
          const SizedBox(height: 10),
          Text(
            '${l10n.adminChildrenAiLastSession}: '
            '${adminDateLabel(context, metrics.lastSessionAt!)}',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
        const Divider(height: 28),
        Text(
          l10n.adminChildrenAiFlags,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (s.recentFlags.isEmpty)
          _EmptyLine(l10n.adminChildrenAiNoFlags)
        else
          for (final flag in s.recentFlags)
            _FlagRow(flag: flag, redirectColor: redirectColor),
        if (!s.transcriptAccess) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.adminChildrenAiPrivacyNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValuesCompat(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// One safety flag: what the topic was, what the buddy did, and when.
class _FlagRow extends StatelessWidget {
  const _FlagRow({required this.flag, required this.redirectColor});

  final AdminChildAiBuddyFlag flag;
  final Color redirectColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final refused = flag.classification == 'needs_refusal';
    final tone = refused ? colorScheme.error : redirectColor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, size: 20, color: tone),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _topicLabel(flag.topic, l10n),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (flag.occurredAt != null)
                  Text(
                    adminDateLabel(context, flag.occurredAt!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          colorScheme.onSurface.withValuesCompat(alpha: 0.55),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AdminUserPill(
            label: refused
                ? l10n.adminChildrenAiRefused
                : l10n.adminChildrenAiRedirected,
            foreground: tone,
            background: tone.withValuesCompat(alpha: 0.12),
          ),
        ],
      ),
    );
  }
}

/// One audit row: what changed, who did it, and when.
class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry});

  final AdminChildActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = entry.isAudit
        ? _actionLabel(entry.action, l10n)
        : (entry.displayTitle ?? l10n.notAvailable);
    return _FeedRow(
      title: title,
      date: entry.displayTimestamp,
      icon: entry.isAudit
          ? Icons.manage_accounts_outlined
          : Icons.notifications_none_rounded,
    );
  }
}

String _actionLabel(String? action, AppLocalizations l10n) {
  switch (action) {
    case 'child.edit':
    case 'child.update':
      return l10n.adminChildrenActionEdited;
    case 'child.deactivate':
      return l10n.adminChildrenActionDeactivated;
    case 'child.delete':
      return l10n.adminChildrenActionDeleted;
    default:
      return action ?? l10n.notAvailable;
  }
}

String _topicLabel(String? topic, AppLocalizations l10n) {
  switch (topic) {
    case 'personal_data':
      return l10n.adminChildrenTopicPersonalData;
    case 'violence':
      return l10n.adminChildrenTopicViolence;
    case 'self_harm':
      return l10n.adminChildrenTopicSelfHarm;
    case 'sexual_content':
      return l10n.adminChildrenTopicSexualContent;
    case 'bullying_or_hate':
      return l10n.adminChildrenTopicBullying;
    case 'general':
      return l10n.adminChildrenTopicGeneral;
    default:
      return topic ?? l10n.notAvailable;
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValuesCompat(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: colorScheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.width,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of a recent-activity list: an icon, the title and when.
class _FeedRow extends StatelessWidget {
  const _FeedRow({
    required this.title,
    required this.date,
    this.icon = Icons.circle_outlined,
  });

  final String title;
  final String? date;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: colorScheme.onSurface.withValuesCompat(alpha: 0.55),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodyMedium),
                if (date != null && date!.isNotEmpty)
                  Text(
                    adminDateLabel(context, date!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          colorScheme.onSurface.withValuesCompat(alpha: 0.55),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface.withValuesCompat(alpha: 0.6),
      ),
    );
  }
}
