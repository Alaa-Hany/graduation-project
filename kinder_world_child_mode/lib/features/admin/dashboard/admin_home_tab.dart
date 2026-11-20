import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_analytics_overview.dart';
import 'package:kinder_world/core/models/admin_audit_log.dart';
import 'package:kinder_world/core/models/admin_cms_models.dart';
import 'package:kinder_world/core/models/admin_support_ticket.dart';
import 'package:kinder_world/core/widgets/app_skeleton_widgets.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminHomeTab extends ConsumerStatefulWidget {
  const AdminHomeTab({super.key});

  @override
  ConsumerState<AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends ConsumerState<AdminHomeTab> {
  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  _AdminDashboardSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard({bool refresh = false}) async {
    if (!mounted) return;
    _setDashboardLoadingState(refresh: refresh);
    final admin = ref.read(currentAdminProvider);
    final repo = ref.read(adminManagementRepositoryProvider);
    final snapshot = await _fetchDashboardSnapshot(
      admin: admin,
      repo: repo,
    );

    if (!mounted) return;
    _applyDashboardSnapshot(snapshot);
  }

  bool _canLoad(dynamic admin, String permission) {
    if (admin == null) return false;
    return admin.isSuperAdmin || admin.hasPermission(permission);
  }

  bool _canOpen(dynamic admin, String permission) {
    if (admin == null) return false;
    return admin.hasPermission(permission);
  }

  void _setDashboardLoadingState({required bool refresh}) {
    setState(() {
      _loading = !refresh;
      _refreshing = refresh;
      _error = null;
    });
  }

  Future<_AdminDashboardSnapshot> _fetchDashboardSnapshot({
    required dynamic admin,
    required AdminManagementRepository repo,
  }) async {
    final sectionErrors = <String>[];

    final results = await Future.wait<dynamic>([
      _loadOptionalSection(
        admin: admin,
        permission: 'admin.analytics.view',
        section: 'overview',
        loader: () => repo.fetchAnalyticsOverview(),
        errors: sectionErrors,
      ),
      _loadOptionalSection(
        admin: admin,
        permission: 'admin.audit.view',
        section: 'audit',
        loader: () => repo.fetchAuditLogs(page: 1),
        errors: sectionErrors,
      ),
      _loadOptionalSection(
        admin: admin,
        permission: 'admin.support.view',
        section: 'support_open',
        loader: () => repo.fetchSupportTickets(status: 'open', page: 1),
        errors: sectionErrors,
      ),
      _loadOptionalSection(
        admin: admin,
        permission: 'admin.support.view',
        section: 'support_in_progress',
        loader: () => repo.fetchSupportTickets(status: 'in_progress', page: 1),
        errors: sectionErrors,
      ),
      _loadOptionalSection(
        admin: admin,
        permission: 'admin.content.view',
        section: 'content_axes',
        loader: () => repo.fetchCmsCatalog(),
        errors: sectionErrors,
      ),
    ]);

    final overview = results[0] as AdminAnalyticsOverview?;
    final auditResponse = results[1] as AdminPagedResponse<AdminAuditLog>?;
    final openTicketResponse =
        results[2] as AdminPagedResponse<AdminSupportTicket>?;
    final inProgressTicketResponse =
        results[3] as AdminPagedResponse<AdminSupportTicket>?;
    final cmsCatalog = results[4] as AdminCmsCatalogResponse?;

    return _AdminDashboardSnapshot(
      overview: overview,
      auditLogs: auditResponse?.items ?? const [],
      pendingTickets: _mergePendingTickets(
        openTickets: openTicketResponse?.items ?? const [],
        inProgressTickets: inProgressTicketResponse?.items ?? const [],
      ),
      axes: cmsCatalog?.axes ?? const [],
      sectionErrors: sectionErrors,
    );
  }

  Future<T?> _loadOptionalSection<T>({
    required dynamic admin,
    required String permission,
    required String section,
    required Future<T> Function() loader,
    required List<String> errors,
  }) async {
    if (!_canLoad(admin, permission)) {
      return null;
    }
    try {
      return await loader();
    } catch (e) {
      errors.add('$section: $e');
      return null;
    }
  }

  List<AdminSupportTicket> _mergePendingTickets({
    required List<AdminSupportTicket> openTickets,
    required List<AdminSupportTicket> inProgressTickets,
  }) {
    final mergedPending = <int, AdminSupportTicket>{};
    for (final ticket in [...openTickets, ...inProgressTickets]) {
      mergedPending[ticket.id] = ticket;
    }
    final pendingTickets = mergedPending.values.toList();
    pendingTickets.sort(
      (a, b) => _parseDate(b.updatedAt ?? b.createdAt)
          .compareTo(_parseDate(a.updatedAt ?? a.createdAt)),
    );
    return pendingTickets;
  }

  void _applyDashboardSnapshot(_AdminDashboardSnapshot snapshot) {
    setState(() {
      _snapshot = snapshot;
      _loading = false;
      _refreshing = false;
      if (!snapshot.hasVisibleData && snapshot.sectionErrors.isNotEmpty) {
        _error = snapshot.sectionErrors.join('\n');
      }
    });
  }

  static DateTime _parseDate(String? value) {
    return DateTime.tryParse(value ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final overview = _snapshot?.overview;
    final totalUsers = (overview?.kpis['total_users'] as num?)?.toInt();
    final totalChildren = (overview?.kpis['active_children'] as num?)?.toInt();
    final openTickets = (overview?.kpis['open_tickets'] as num?)?.toInt() ??
        _snapshot?.pendingTickets.length;
    final activitiesToday =
        (overview?.kpis['activities_today'] as num?)?.toInt();
    // Section links only lead somewhere; their numbers repeated the stat
    // cards above them.
    final actionCards = <_DashboardActionCardData>[
      if (_canOpen(admin, 'admin.users.view'))
        _DashboardActionCardData(
          icon: Icons.people_outline,
          label: l10n.adminSidebarUsers,
          route: Routes.adminUsers,
          accent: colorScheme.primaryContainer,
        ),
      if (_canOpen(admin, 'admin.children.view'))
        _DashboardActionCardData(
          icon: Icons.child_care_outlined,
          label: l10n.adminSidebarChildren,
          route: Routes.adminChildren,
          accent: colorScheme.secondaryContainer,
        ),
      if (_canOpen(admin, 'admin.content.view'))
        _DashboardActionCardData(
          icon: Icons.auto_stories_outlined,
          label: l10n.adminSidebarContent,
          route: Routes.adminContent,
          accent: colorScheme.tertiaryContainer,
        ),
      if (_canOpen(admin, 'admin.analytics.view'))
        _DashboardActionCardData(
          icon: Icons.insights_outlined,
          label: l10n.adminSidebarReports,
          route: Routes.adminReports,
          accent: colorScheme.primary.withValuesCompat(alpha: 0.12),
        ),
      if (_canOpen(admin, 'admin.support.view'))
        _DashboardActionCardData(
          icon: Icons.support_agent_outlined,
          label: l10n.adminSidebarSupport,
          route: Routes.adminSupport,
          accent: colorScheme.errorContainer,
        ),
      if (_canOpen(admin, 'admin.subscription.view'))
        _DashboardActionCardData(
          icon: Icons.workspace_premium_outlined,
          label: l10n.adminSidebarSubscriptions,
          route: Routes.adminSubscriptions,
          accent: colorScheme.secondary.withValuesCompat(alpha: 0.14),
        ),
      if (_canOpen(admin, 'admin.audit.view'))
        _DashboardActionCardData(
          icon: Icons.history_rounded,
          label: l10n.adminSidebarAudit,
          route: Routes.adminAudit,
          accent: colorScheme.surfaceContainerHighest,
        ),
      if (_canOpen(admin, 'admin.admins.manage'))
        _DashboardActionCardData(
          icon: Icons.manage_accounts_outlined,
          label: l10n.adminSidebarAdmins,
          route: Routes.adminAdmins,
          accent: colorScheme.primary.withValuesCompat(alpha: 0.16),
        ),
      if (_canOpen(admin, 'admin.settings.edit'))
        _DashboardActionCardData(
          icon: Icons.tune_outlined,
          label: l10n.adminSidebarSettings,
          route: Routes.adminSettings,
          accent: colorScheme.surfaceContainerHigh,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final pad = compact ? 16.0 : 24.0;
        // Card widths come from the width inside the page padding. The old
        // maths used the full width, so two cards never fitted on one row
        // and every card stacked in a narrow column.
        final inner = constraints.maxWidth - pad * 2;
        double columnWidth(double space, int columns) =>
            (space - 12 * (columns - 1)) / columns;
        final statWidth = columnWidth(inner, inner >= 760 ? 4 : 2);
        final linkWidth = columnWidth(
          inner,
          // Two to a row even on a phone: nine links one under another
          // made a long list before the content numbers.
          inner >= 900
              ? 3
              : inner >= 320
                  ? 2
                  : 1,
        );
        // Axis cards sit inside a section card with 16 padding each side.
        final axisSpace = inner - 32;
        final axisWidth = columnWidth(
          axisSpace,
          axisSpace >= 840
              ? 3
              : axisSpace >= 520
                  ? 2
                  : 1,
        );
        final feedWidth = inner >= 900 ? columnWidth(inner, 2) : inner;

        Widget heading(String text) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                text,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            );

        return SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting, refresh and the admin's role. The section buttons
              // that used to sit here repeated the sidebar and the links
              // below, so they are gone.
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(compact ? 20 : 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValuesCompat(alpha: 0.75),
                    ],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.adminDashboardWelcome}, ${admin?.name ?? admin?.email ?? l10n.adminRoleSupportAdmin}!',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.adminDashboardSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            colorScheme.onPrimary.withValuesCompat(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _refreshing
                              ? null
                              : () => _loadDashboard(refresh: true),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorScheme.onPrimary,
                            side: BorderSide(
                                color: colorScheme.onPrimary
                                    .withValuesCompat(alpha: 0.5)),
                          ),
                          icon: _refreshing
                              ? SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(l10n.adminRefreshTooltip),
                        ),
                        for (final role in admin?.roles ?? const <String>[])
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.onPrimary
                                  .withValuesCompat(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 16,
                                  color: colorScheme.onPrimary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  adminRoleLabel(role, l10n),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              heading(l10n.adminSidebarOverview),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatCard(
                    width: statWidth,
                    icon: Icons.people_outline,
                    label: l10n.adminSidebarUsers,
                    value: _formatCompact(totalUsers),
                    isLoading: _loading,
                    color: colorScheme.primaryContainer,
                    iconColor: colorScheme.onPrimaryContainer,
                  ),
                  _StatCard(
                    width: statWidth,
                    icon: Icons.child_care_outlined,
                    label: l10n.adminSidebarChildren,
                    value: _formatCompact(totalChildren),
                    isLoading: _loading,
                    color: colorScheme.secondaryContainer,
                    iconColor: colorScheme.onSecondaryContainer,
                  ),
                  _StatCard(
                    width: statWidth,
                    icon: Icons.bolt_outlined,
                    label: l10n.adminAnalyticsActivitiesToday,
                    value: _formatCompact(activitiesToday),
                    isLoading: _loading,
                    color: colorScheme.tertiaryContainer,
                    iconColor: colorScheme.onTertiaryContainer,
                  ),
                  _StatCard(
                    width: statWidth,
                    icon: Icons.support_agent_outlined,
                    label: l10n.adminSidebarSupport,
                    value: _formatCompact(openTickets),
                    isLoading: _loading,
                    color: colorScheme.errorContainer,
                    iconColor: colorScheme.onErrorContainer,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (actionCards.isNotEmpty) ...[
                heading(l10n.adminDashboardSectionsTitle),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: actionCards.map((card) {
                    return _DashboardActionCard(
                      width: linkWidth,
                      data: card,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],
              if (_loading)
                const AdminOverviewSkeleton()
              else if (_error != null)
                AdminErrorState(
                  message: _error!,
                  onRetry: _loadDashboard,
                )
              else ...[
                if (_snapshot?.axes.isNotEmpty == true) ...[
                  _SectionCard(
                    width: double.infinity,
                    title: l10n.adminCmsTitle,
                    icon: Icons.auto_stories_outlined,
                    actionLabel: l10n.adminSidebarContent,
                    onAction: () => context.go(Routes.adminContent),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children:
                          (_snapshot?.axes ?? const <AdminCmsAxisSummary>[])
                              .map(
                                (axis) => _AxisOverviewCard(
                                  width: axisWidth,
                                  axis: axis,
                                  categoriesLabel: l10n.adminCmsCategoriesTab,
                                  contentsLabel: l10n.adminCmsContentsTab,
                                  quizzesLabel: l10n.adminCmsQuizzesTab,
                                  onTap: () => context.go(Routes.adminContent),
                                ),
                              )
                              .toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _SectionCard(
                      width: feedWidth,
                      title: l10n.adminAuditTitle,
                      icon: Icons.history_rounded,
                      actionLabel: l10n.adminSidebarAudit,
                      onAction: () => context.go(Routes.adminAudit),
                      child: _AuditFeed(
                        logs: _snapshot?.auditLogs ?? const [],
                        emptyLabel: l10n.adminAuditNoLogs,
                        l10n: l10n,
                      ),
                    ),
                    _SectionCard(
                      width: feedWidth,
                      title: l10n.adminSupportTicketsTitle,
                      icon: Icons.support_agent_outlined,
                      actionLabel: l10n.adminSidebarSupport,
                      onAction: () => context.go(Routes.adminSupport),
                      child: _SupportQueue(
                        tickets: _snapshot?.pendingTickets ?? const [],
                        emptyLabel: l10n.adminSupportNoTickets,
                        l10n: l10n,
                      ),
                    ),
                  ],
                ),
              ],
              if (admin?.permissions.isNotEmpty == true) ...[
                const SizedBox(height: 24),
                // The permission keys are for checking access, so they stay
                // folded away until asked for.
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: Icon(
                      Icons.verified_user_outlined,
                      color: colorScheme.primary,
                    ),
                    title: Text(
                      l10n.adminDashboardPermissionsTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: admin!.permissions.map((permission) {
                          return Chip(
                            label: Text(
                              permission,
                              textDirection: TextDirection.ltr,
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _formatCompact(int? value) {
    if (value == null) {
      return '—';
    }
    return NumberFormat.compact().format(value);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    this.isLoading = false,
    required this.color,
    required this.iconColor,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final bool isLoading;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < 520;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(compact ? 14 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(height: 14),
              if (isLoading)
                const AppSkeletonBox(
                  width: 72,
                  height: 28,
                  radius: 12,
                  variant: AppSkeletonVariant.admin,
                )
              else
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: compact ? 24 : null,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color:
                      theme.colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                  fontSize: compact ? 12 : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardActionCardData {
  const _DashboardActionCardData({
    required this.icon,
    required this.label,
    required this.route,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String route;
  final Color accent;
}

class _DashboardActionCard extends StatelessWidget {
  const _DashboardActionCard({
    required this.width,
    required this.data,
  });

  final double width;
  final _DashboardActionCardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Two to a row on a phone: tighter padding and no chevron, so a name
    // like "المستخدمون" stays on one line instead of breaking mid-word.
    final narrow = width < 240;

    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(data.route),
        child: Ink(
          padding: EdgeInsets.all(narrow ? 12 : 16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant.withValuesCompat(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(narrow ? 8 : 10),
                decoration: BoxDecoration(
                  color: data.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  data.icon,
                  color: colorScheme.onSurface,
                  size: 20,
                ),
              ),
              SizedBox(width: narrow ? 10 : 12),
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!narrow)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminDashboardSnapshot {
  const _AdminDashboardSnapshot({
    required this.overview,
    required this.auditLogs,
    required this.pendingTickets,
    required this.axes,
    required this.sectionErrors,
  });

  final AdminAnalyticsOverview? overview;
  final List<AdminAuditLog> auditLogs;
  final List<AdminSupportTicket> pendingTickets;
  final List<AdminCmsAxisSummary> axes;
  final List<String> sectionErrors;

  bool get hasVisibleData {
    return overview != null ||
        auditLogs.isNotEmpty ||
        pendingTickets.isNotEmpty ||
        axes.isNotEmpty;
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.width,
    required this.title,
    required this.icon,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final double width;
  final String title;
  final IconData icon;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (actionLabel != null && onAction != null)
                    TextButton(
                      onPressed: onAction,
                      child: Text(actionLabel!),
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

class _AuditFeed extends StatelessWidget {
  const _AuditFeed({
    required this.logs,
    required this.emptyLabel,
    required this.l10n,
  });

  final List<AdminAuditLog> logs;
  final String emptyLabel;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (logs.isEmpty) {
      return Text(
        emptyLabel,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurface.withValuesCompat(alpha: 0.6),
        ),
      );
    }

    return Column(
      children: logs.take(4).map((log) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsetsDirectional.only(top: 6, end: 8),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Action keys like "user.disable" read left to right
                    // even on an Arabic page.
                    Text(
                      '${log.action} · ${log.entityType}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _adminIdentity(log.admin),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                      ),
                    ),
                    if (log.timestamp != null)
                      Text(
                        _formatDate(context, log.timestamp!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface
                              .withValuesCompat(alpha: 0.45),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _adminIdentity(Map<String, dynamic>? admin) {
    if (admin == null) return '-';
    return admin['email']?.toString() ??
        admin['name']?.toString() ??
        admin['id']?.toString() ??
        '-';
  }

  /// In the app language ("17 نوفمبر، 9:30 ص"), not always English.
  String _formatDate(BuildContext context, String raw) {
    final date = DateTime.tryParse(raw)?.toLocal();
    if (date == null) return raw;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.MMMd(locale).add_jm().format(date);
  }
}

class _SupportQueue extends StatelessWidget {
  const _SupportQueue({
    required this.tickets,
    required this.emptyLabel,
    required this.l10n,
  });

  final List<AdminSupportTicket> tickets;
  final String emptyLabel;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (tickets.isEmpty) {
      return Text(
        emptyLabel,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurface.withValuesCompat(alpha: 0.6),
        ),
      );
    }
    return Column(
      children: tickets.take(4).map((ticket) {
        final isOpen = ticket.status == 'open';
        final statusLabel = isOpen
            ? l10n.adminSupportStatusOpen
            : l10n.adminSupportStatusInProgress;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOpen
                      ? colorScheme.errorContainer
                      : colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isOpen ? colorScheme.error : colorScheme.tertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.subject,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      ticket.requester?['email']?.toString() ??
                          ticket.email ??
                          '-',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AxisOverviewCard extends StatelessWidget {
  const _AxisOverviewCard({
    required this.width,
    required this.axis,
    required this.categoriesLabel,
    required this.contentsLabel,
    required this.quizzesLabel,
    this.onTap,
  });

  final double width;
  final AdminCmsAxisSummary axis;
  final String categoriesLabel;
  final String contentsLabel;
  final String quizzesLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Lead with the name in the app language; the other one goes under it.
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final english = axis.titleEn.isNotEmpty ? axis.titleEn : axis.key;
    final title = arabic && axis.titleAr.isNotEmpty ? axis.titleAr : english;
    final subtitle = arabic ? english : axis.titleAr;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colorScheme.outlineVariant.withValuesCompat(alpha: 0.6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty && subtitle != title) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _AxisMetricChip(
                    icon: Icons.category_outlined,
                    label: categoriesLabel,
                    value: axis.categoryCount,
                  ),
                  _AxisMetricChip(
                    icon: Icons.article_outlined,
                    label: contentsLabel,
                    value: axis.contentCount,
                  ),
                  _AxisMetricChip(
                    icon: Icons.quiz_outlined,
                    label: quizzesLabel,
                    value: axis.quizCount,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AxisMetricChip extends StatelessWidget {
  const _AxisMetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            '$value',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
