import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_analytics_overview.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';

class AdminAnalyticsScreen extends ConsumerStatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  ConsumerState<AdminAnalyticsScreen> createState() =>
      _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends ConsumerState<AdminAnalyticsScreen> {
  bool _loading = true;
  String _range = 'week';
  String? _error;
  AdminAnalyticsOverview? _overview;
  AdminAnalyticsUsage? _usage;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(adminManagementRepositoryProvider);
      final results = await Future.wait<dynamic>([
        repo.fetchAnalyticsOverview(),
        repo.fetchAnalyticsUsage(_range),
      ]);
      if (!mounted) return;
      setState(() {
        _overview = results[0] as AdminAnalyticsOverview;
        _usage = results[1] as AdminAnalyticsUsage;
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

  static final ButtonStyle _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.analytics.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 760;
      return SingleChildScrollView(
        padding: EdgeInsets.all(compact ? 16 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminPageHeader(
                  title: l10n.adminAnalyticsTitle,
                  subtitle: l10n.adminAnalyticsSubtitle,
                  actions: [
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: 'week',
                          label: Text(l10n.adminAnalyticsRangeWeek),
                        ),
                        ButtonSegment(
                          value: 'month',
                          label: Text(l10n.adminAnalyticsRangeMonth),
                        ),
                      ],
                      selected: {_range},
                      onSelectionChanged: _loading
                          ? null
                          : (selection) {
                              setState(() => _range = selection.first);
                              _loadAnalytics();
                            },
                    ),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : _loadAnalytics,
                      style: _naturalSize,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.adminRefreshTooltip),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_loading)
                  const AdminLoadingState()
                else if (_error != null)
                  AdminErrorState(message: _error!, onRetry: _loadAnalytics)
                else if (_overview == null || _usage == null)
                  AdminEmptyState(
                    message: l10n.adminAnalyticsNoData,
                    icon: Icons.analytics_outlined,
                  )
                else ...[
                  _KpiGrid(overview: _overview!),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, constraints) {
                    final usage = _UsageCard(usage: _usage!);
                    final side = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SubscriptionsCard(overview: _overview!),
                        const SizedBox(height: 16),
                        _TicketsCard(tickets: _overview!.recentTickets),
                      ],
                    );
                    if (constraints.maxWidth < 900) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [usage, const SizedBox(height: 16), side],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: usage),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: side),
                      ],
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// A bordered panel with an icon and a title, like the other admin cards.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 28),
              child: Text(
                subtitle!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.overview});

  final AdminAnalyticsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final items = [
      (
        l10n.adminAnalyticsTotalUsers,
        overview.kpis['total_users'] ?? 0,
        Icons.people_outline,
        scheme.primary,
      ),
      (
        l10n.adminAnalyticsActiveChildren,
        overview.kpis['active_children'] ?? 0,
        Icons.child_care_outlined,
        scheme.secondary,
      ),
      (
        l10n.adminAnalyticsActivitiesToday,
        overview.kpis['activities_today'] ?? 0,
        Icons.bolt_outlined,
        scheme.tertiary,
      ),
      (
        l10n.adminAnalyticsOpenTickets,
        overview.kpis['open_tickets'] ?? 0,
        Icons.support_agent_outlined,
        scheme.error,
      ),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 12.0;
      final columns = constraints.maxWidth >= 720 ? 4 : 2;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (label, value, icon, tone) in items)
            SizedBox(
              width: width,
              child: _KpiCard(
                label: label,
                value: number.format(value),
                icon: icon,
                tone: tone,
              ),
            ),
        ],
      );
    });
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: tone),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// "24 Oct" / "24 أكتوبر" with Western digits, like every other number on
/// the admin pages (intl would switch Arabic to ٢٤).
String _dayMonth(DateTime date, String locale) => locale.startsWith('ar')
    ? '${date.day} ${DateFormat.MMMM(locale).format(date)}'
    : DateFormat.MMMd(locale).format(date);

class _UsageCard extends StatelessWidget {
  const _UsageCard({required this.usage});

  final AdminAnalyticsUsage usage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dates = [
      for (final point in usage.points) DateTime.tryParse(point.date),
    ];
    final span = dates.isNotEmpty && dates.first != null && dates.last != null
        ? '${_dayMonth(dates.first!, locale)} – ${_dayMonth(dates.last!, locale)}'
        : null;
    final series = [
      (l10n.adminAnalyticsNewUsers, scheme.primary),
      (l10n.adminAnalyticsNewChildren, scheme.secondary),
      (l10n.adminAnalyticsActivities, scheme.tertiary),
      (l10n.adminAnalyticsTickets, scheme.error),
    ];
    return _Panel(
      icon: Icons.bar_chart_rounded,
      title: l10n.adminAnalyticsUsageTitle,
      subtitle: span,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (usage.points.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.adminAnalyticsNoData,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          else
            _UsageChart(
              points: usage.points,
              dates: dates,
              series: series,
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final (label, color) in series)
                _LegendDot(color: color, label: label),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubscriptionsCard extends StatelessWidget {
  const _SubscriptionsCard({required this.overview});

  final AdminAnalyticsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total =
        overview.subscriptionsByPlan.values.fold<int>(0, (a, b) => a + b);
    return _Panel(
      icon: Icons.pie_chart_outline_rounded,
      title: l10n.adminAnalyticsSubscriptionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in overview.subscriptionsByPlan.entries) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    adminPlanLabel(entry.key, l10n),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${entry.value}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total > 0 ? (entry.value / total).clamp(0.0, 1.0) : 0,
                minHeight: 8,
                backgroundColor: scheme.primary.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
              ),
            ),
            const SizedBox(height: 14),
          ],
          const Divider(height: 8),
          const SizedBox(height: 8),
          _SummaryRow(
            label: l10n.adminAnalyticsPaidSubscriptions,
            value: '${overview.paidSubscriptions}',
          ),
          const SizedBox(height: 6),
          _SummaryRow(
            label: l10n.adminAnalyticsFreeSubscriptions,
            value: '${overview.freeSubscriptions}',
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        const SizedBox(width: 12),
        Text(
          value,
          style:
              theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _TicketsCard extends StatelessWidget {
  const _TicketsCard({required this.tickets});

  final List<Map<String, dynamic>> tickets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Panel(
      icon: Icons.confirmation_num_outlined,
      title: l10n.adminAnalyticsRecentTickets,
      child: tickets.isEmpty
          ? Text(
              l10n.adminAnalyticsNoData,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, ticket) in tickets.indexed) ...[
                  if (i > 0) const Divider(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ticket['subject']?.toString() ?? '—',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if ((ticket['email']?.toString() ?? '')
                                .isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                ticket['email'].toString(),
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TicketStatusPill(
                        status: ticket['status']?.toString() ?? '',
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _TicketStatusPill extends StatelessWidget {
  const _TicketStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (String label, Color tone) = switch (status.toLowerCase()) {
      'open' => (l10n.adminSupportStatusOpen, scheme.error),
      'in_progress' => (l10n.adminSupportStatusInProgress, scheme.tertiary),
      'resolved' => (l10n.adminSupportStatusResolved, scheme.secondary),
      'closed' => (l10n.adminSupportStatusClosed, scheme.outline),
      _ => (status, scheme.outline),
    };
    return AdminUserPill(
      label: label,
      foreground: tone,
      background: tone.withValues(alpha: 0.12),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Grouped bars per day. The axis shows the day number only (the month
/// range is in the card subtitle), so labels never get cut to "..Nov".
class _UsageChart extends StatelessWidget {
  const _UsageChart({
    required this.points,
    required this.dates,
    required this.series,
  });

  final List<AdminAnalyticsUsagePoint> points;
  final List<DateTime?> dates;
  final List<(String, Color)> series;

  static const double _minSlot = 36;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final maxValue = points.fold<int>(
      1,
      (current, p) => math.max(
        current,
        math.max(
            math.max(p.users, p.children), math.max(p.activities, p.tickets)),
      ),
    );

    return LayoutBuilder(builder: (context, constraints) {
      final fits = points.length * _minSlot <= constraints.maxWidth;
      final slot = fits ? constraints.maxWidth / points.length : _minSlot;
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, point) in points.indexed)
            SizedBox(
              width: slot,
              child: _bar(context, point, dates[i], locale, maxValue, theme),
            ),
        ],
      );
      return SizedBox(
        height: 220,
        child: fits
            ? row
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: row,
              ),
      );
    });
  }

  Widget _bar(
    BuildContext context,
    AdminAnalyticsUsagePoint point,
    DateTime? date,
    String locale,
    int maxValue,
    ThemeData theme,
  ) {
    final values = [
      point.users,
      point.children,
      point.activities,
      point.tickets
    ];
    final dayLabel = date == null ? point.label : '${date.day}';
    final fullDate = date == null
        ? point.label
        : '${DateFormat.EEEE(locale).format(date)} ${_dayMonth(date, locale)}';
    final details = [
      fullDate,
      for (final (i, (label, _)) in series.indexed) '$label: ${values[i]}',
    ].join('\n');
    return Tooltip(
      message: details,
      child: Semantics(
        label: details,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (i, (_, color)) in series.indexed) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 10),
                          child: _segment(color, values[i], maxValue),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dayLabel,
                maxLines: 1,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segment(Color color, int value, int maxValue) {
    final factor = value == 0 ? 0.0 : (value / maxValue).clamp(0.04, 1.0);
    return FractionallySizedBox(
      heightFactor: factor,
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
