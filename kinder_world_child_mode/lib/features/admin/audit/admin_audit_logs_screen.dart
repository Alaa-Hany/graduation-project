import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_audit_log.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_filter_bar.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';

/// Every action the API writes to the log; the filter matches exactly.
const _actions = [
  'admin_auth.login',
  'admin_auth.login_failed',
  'admin_auth.login_locked',
  'admin_auth.login_disabled',
  'admin_auth.suspicious_ip_change',
  'admin_auth.logout',
  'admin_user.create',
  'admin_user.update',
  'admin_user.enable',
  'admin_user.disable',
  'admin_user.assign_role',
  'admin_user.remove_role',
  'role.create',
  'role.update',
  'role.update_permissions',
  'user.create',
  'user.edit',
  'user.enable',
  'user.disable',
  'user.delete',
  'user.override_plan',
  'user.reset_password',
  'child.edit',
  'child.deactivate',
  'child.delete',
  'content.create',
  'content.edit',
  'content.publish',
  'content.unpublish',
  'content.delete',
  'content.media.upload',
  'category.create',
  'category.edit',
  'category.delete',
  'quiz.create',
  'quiz.edit',
  'quiz.delete',
  'subscription.override_plan',
  'subscription.cancel',
  'subscription.refund',
  'subscription.reconcile',
  'support.assign',
  'support.reply',
  'support.resolve',
  'support.close',
  'settings.update',
];

class AdminAuditLogsScreen extends ConsumerStatefulWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  ConsumerState<AdminAuditLogsScreen> createState() =>
      _AdminAuditLogsScreenState();
}

class _AdminAuditLogsScreenState extends ConsumerState<AdminAuditLogsScreen> {
  final _adminIdController = TextEditingController();
  final _dateFromController = TextEditingController();
  final _dateToController = TextEditingController();
  String _action = '';
  int _page = 1;
  bool _loading = true;
  String? _error;
  List<AdminAuditLog> _logs = const [];
  Map<String, dynamic> _pagination = const {};

  // Buttons take the theme's full width; let them keep their own size.
  static final _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _adminIdController.dispose();
    _dateFromController.dispose();
    _dateToController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _adminIdController.text.trim().isNotEmpty ||
      _action.isNotEmpty ||
      _dateFromController.text.isNotEmpty ||
      _dateToController.text.isNotEmpty;

  Future<void> _loadLogs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response =
          await ref.read(adminManagementRepositoryProvider).fetchAuditLogs(
                adminId: _adminIdController.text.trim(),
                action: _action,
                dateFrom: _dateFromController.text.trim(),
                dateTo: _dateToController.text.trim(),
                page: _page,
              );
      if (!mounted) return;
      setState(() {
        _logs = response.items;
        _pagination = response.pagination;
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

  void _applyFilters() {
    setState(() => _page = 1);
    _loadLogs();
  }

  void _clearFilters() {
    _adminIdController.clear();
    _dateFromController.clear();
    _dateToController.clear();
    setState(() {
      _action = '';
      _page = 1;
    });
    _loadLogs();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate({
    required TextEditingController controller,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final now = DateTime.now();
    DateTime initialDate = now;
    final existing = controller.text.trim();
    if (existing.isNotEmpty) {
      final parsed = DateTime.tryParse(existing);
      if (parsed != null) {
        initialDate = parsed;
      }
    }
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      controller.text = _formatDate(picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.audit.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        // On a phone the bar stacks its fields; let each take the bar's width.
        double width(double wide) => compact ? double.infinity : wide;
        InputDecoration field(String label, IconData icon) => InputDecoration(
              labelText: label,
              isDense: true,
              border: const OutlineInputBorder(),
              prefixIcon: Icon(icon, size: 18),
            );
        final lastDate = DateTime.now().add(const Duration(days: 365));
        return SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: l10n.adminAuditTitle,
                    subtitle: l10n.adminAuditSubtitle,
                    actions: [
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _loadLogs,
                        style: _naturalSize,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AdminFilterBar(
                    trailing: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _applyFilters,
                          style: _naturalSize,
                          icon: const Icon(Icons.search_rounded, size: 18),
                          label: Text(l10n.adminAuditApplyFilters),
                        ),
                        if (_hasFilters)
                          TextButton.icon(
                            onPressed: _clearFilters,
                            style: _naturalSize,
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            label: Text(l10n.adminAuditClearFilters),
                          ),
                      ],
                    ),
                    children: [
                      SizedBox(
                        width: width(240),
                        child: DropdownButtonFormFieldCompat<String>(
                          initialValue: _action,
                          isExpanded: true,
                          isDense: true,
                          decoration: field(
                            l10n.adminAuditActionFilter,
                            Icons.bolt_outlined,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text(l10n.adminAuditActionAll),
                            ),
                            for (final action in _actions)
                              DropdownMenuItem(
                                value: action,
                                child: Text(
                                  l10n.adminAuditActionName(action) ?? action,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            setState(() => _action = value ?? '');
                            _applyFilters();
                          },
                        ),
                      ),
                      SizedBox(
                        width: width(190),
                        child: TextField(
                          controller: _adminIdController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: field(
                            l10n.adminAuditAdminFilter,
                            Icons.person_outline,
                          ),
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _applyFilters(),
                        ),
                      ),
                      SizedBox(
                        width: width(160),
                        child: TextField(
                          controller: _dateFromController,
                          readOnly: true,
                          decoration: field(
                            l10n.adminAuditDateFromFilter,
                            Icons.calendar_today_outlined,
                          ),
                          onTap: () => _pickDate(
                            controller: _dateFromController,
                            firstDate: DateTime(2020),
                            lastDate: lastDate,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: width(160),
                        child: TextField(
                          controller: _dateToController,
                          readOnly: true,
                          decoration: field(
                            l10n.adminAuditDateToFilter,
                            Icons.event_outlined,
                          ),
                          onTap: () => _pickDate(
                            controller: _dateToController,
                            firstDate: DateTime(2020),
                            lastDate: lastDate,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _loadLogs)
                  else if (_logs.isEmpty)
                    AdminEmptyState(
                      message: l10n.adminAuditNoLogs,
                      icon: Icons.manage_search_rounded,
                    )
                  else ...[
                    for (final (i, log) in _logs.indexed) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _AuditEntry(log: log, wide: !compact),
                    ],
                    const SizedBox(height: 16),
                    AdminPaginationBar(
                      summary: l10n.adminPaginationSummary(
                        (_pagination['page'] as int?) ?? _page,
                        (_pagination['total_pages'] as int?) ?? 1,
                        (_pagination['total'] as int?) ?? _logs.length,
                      ),
                      hasPrevious:
                          (_pagination['has_previous'] as bool?) ?? false,
                      hasNext: (_pagination['has_next'] as bool?) ?? false,
                      previousLabel: l10n.adminPaginationPrevious,
                      nextLabel: l10n.adminPaginationNext,
                      onPrevious: () {
                        setState(() => _page -= 1);
                        _loadLogs();
                      },
                      onNext: () {
                        setState(() => _page += 1);
                        _loadLogs();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _Tone { risk, add, neutral }

_Tone _toneOf(String action) {
  final verb = action.split('.').last;
  if (verb.startsWith('login_') ||
      verb == 'suspicious_ip_change' ||
      verb.contains('delete') ||
      verb.contains('disable') ||
      verb.contains('deactivate') ||
      verb == 'cancel' ||
      verb == 'refund' ||
      verb == 'remove_role') {
    return _Tone.risk;
  }
  if (verb == 'create' || verb == 'publish' || verb == 'enable') {
    return _Tone.add;
  }
  return _Tone.neutral;
}

IconData _iconOf(String entityType, String action) {
  final scope = entityType.isNotEmpty ? entityType : action.split('.').first;
  switch (scope) {
    case 'admin_auth':
      return Icons.login_rounded;
    case 'admin_user':
    case 'role':
      return Icons.admin_panel_settings_outlined;
    case 'user':
      return Icons.person_outline_rounded;
    case 'child':
      return Icons.child_care_rounded;
    case 'content':
    case 'content_media':
    case 'category':
    case 'quiz':
      return Icons.menu_book_outlined;
    case 'subscription':
      return Icons.workspace_premium_outlined;
    case 'support':
    case 'support_ticket':
      return Icons.support_agent_outlined;
    case 'settings':
    case 'system_settings':
      return Icons.tune_rounded;
    default:
      return Icons.history_rounded;
  }
}

class _AuditEntry extends StatelessWidget {
  const _AuditEntry({required this.log, required this.wide});

  final AdminAuditLog log;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final tone = switch (_toneOf(log.action)) {
      _Tone.risk => scheme.error,
      _Tone.add => scheme.primary,
      _Tone.neutral => scheme.onSurfaceVariant,
    };
    final title = l10n.adminAuditActionName(log.action) ?? log.action;
    final entityName =
        l10n.adminAuditEntityName(log.entityType) ?? log.entityType;
    // Settings are one record; its id says nothing.
    final target = log.entityId.isEmpty || log.entityType.contains('settings')
        ? entityName
        : l10n.adminAuditEntityRef(entityName, log.entityId);
    final email = log.admin?['email']?.toString() ?? '';
    final who =
        l10n.adminAuditBy(email.isNotEmpty ? email : l10n.adminAuditSystem);
    final when =
        log.timestamp == null ? null : adminDateLabel(context, log.timestamp!);
    final network = [
      if ((log.ipAddress ?? '').isNotEmpty) log.ipAddress!,
      if ((log.userAgent ?? '').isNotEmpty) log.userAgent!,
    ].join(' • ');

    final icon = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tone.withValuesCompat(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(_iconOf(log.entityType, log.action), size: 20, color: tone),
    );
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(color: muted);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
              theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(target, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(
          who,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: mutedStyle,
        ),
        if (network.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            network,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: mutedStyle,
          ),
        ],
        if (!wide && when != null) ...[
          const SizedBox(height: 4),
          Text(when, style: mutedStyle),
        ],
      ],
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(child: details),
          if (wide && when != null) ...[
            const SizedBox(width: 12),
            Text(when, style: mutedStyle),
          ],
        ],
      ),
    );
  }
}
