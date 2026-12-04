import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_support_ticket.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_confirm_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_filter_bar.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';

class AdminSupportTicketsScreen extends ConsumerStatefulWidget {
  const AdminSupportTicketsScreen({super.key});

  @override
  ConsumerState<AdminSupportTicketsScreen> createState() =>
      _AdminSupportTicketsScreenState();
}

class _AdminSupportTicketsScreenState
    extends ConsumerState<AdminSupportTicketsScreen> {
  String _status = '';
  String _category = '';
  int _page = 1;
  bool _loading = true;
  bool _detailLoading = false;
  bool _compact = false;
  String? _error;
  String? _detailError;
  List<AdminSupportTicket> _tickets = const [];
  Map<String, dynamic> _pagination = const {};
  AdminSupportTicket? _selectedTicket;
  final _detailsKey = GlobalKey();

  static final ButtonStyle _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets({int? selectTicketId}) async {
    setState(() {
      _loading = true;
      _error = null;
      _detailError = null;
    });
    try {
      final response = await ref
          .read(adminManagementRepositoryProvider)
          .fetchSupportTickets(
              status: _status, category: _category, page: _page);
      AdminSupportTicket? selected = _selectedTicket;
      final targetId = selectTicketId ?? _selectedTicket?.id;
      if (targetId != null) {
        selected = response.items.cast<AdminSupportTicket?>().firstWhere(
              (item) => item?.id == targetId,
              orElse: () => _selectedTicket,
            );
      }
      if (!mounted) return;
      setState(() {
        _tickets = response.items;
        _pagination = response.pagination;
        _selectedTicket =
            selected ?? (_tickets.isNotEmpty ? _tickets.first : null);
        _loading = false;
        _detailLoading = false;
      });
      if (_selectedTicket != null) {
        await _loadTicketDetails(_selectedTicket!.id, quiet: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _detailLoading = false;
      });
    }
  }

  Future<void> _loadTicketDetails(int ticketId, {bool quiet = false}) async {
    final placeholder = _tickets.cast<AdminSupportTicket?>().firstWhere(
          (item) => item?.id == ticketId,
          orElse: () => _selectedTicket,
        );
    setState(() {
      _selectedTicket = placeholder;
      _detailLoading = true;
      _detailError = null;
      if (!quiet) {
        _error = null;
      }
    });
    try {
      final ticket = await ref
          .read(adminManagementRepositoryProvider)
          .fetchSupportTicketDetail(ticketId);
      if (!mounted) return;
      setState(() {
        _selectedTicket = ticket;
        _detailLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _detailError = e.toString();
        _detailLoading = false;
      });
    }
  }

  /// On a phone the details sit under the list, so bring them into view.
  Future<void> _openTicket(int ticketId) async {
    await _loadTicketDetails(ticketId);
    if (!mounted || !_compact) return;
    final target = _detailsKey.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _replyToTicket() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminSupportReply),
        content: TextField(
          controller: controller,
          minLines: 4,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: l10n.adminSupportReplyHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.sendMessage),
          ),
        ],
      ),
    );
    if (confirmed != true || _selectedTicket == null) return;
    await ref
        .read(adminManagementRepositoryProvider)
        .replySupportTicket(_selectedTicket!.id, controller.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminSupportReplySuccess)),
    );
    await _loadTickets(selectTicketId: _selectedTicket!.id);
  }

  Future<void> _assignToMe() async {
    final l10n = AppLocalizations.of(context)!;
    final ticket = _selectedTicket;
    if (ticket == null) return;
    await ref
        .read(adminManagementRepositoryProvider)
        .assignSupportTicket(ticket.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminSupportAssignSuccess)),
    );
    await _loadTickets(selectTicketId: ticket.id);
  }

  Future<void> _resolveTicket() async {
    final l10n = AppLocalizations.of(context)!;
    final ticket = _selectedTicket;
    if (ticket == null) return;
    await ref
        .read(adminManagementRepositoryProvider)
        .resolveSupportTicket(ticket.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminSupportResolveSuccess)),
    );
    await _loadTickets(selectTicketId: ticket.id);
  }

  Future<void> _closeTicket() async {
    final l10n = AppLocalizations.of(context)!;
    final ticket = _selectedTicket;
    if (ticket == null) return;
    final confirmed = await showAdminConfirmDialog(
      context: context,
      title: l10n.adminSupportClose,
      message: l10n.adminSupportCloseConfirm,
      confirmLabel: l10n.adminSupportClose,
    );
    if (!confirmed) return;
    await ref
        .read(adminManagementRepositoryProvider)
        .closeSupportTicket(ticket.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminSupportCloseSuccess)),
    );
    await _loadTickets(selectTicketId: ticket.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.support.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _compact = constraints.maxWidth < 760;
        // On a phone the bar stacks its fields; let each take the bar's width.
        final fieldWidth = _compact ? double.infinity : 240.0;
        return SingleChildScrollView(
          padding: EdgeInsets.all(_compact ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: l10n.adminSupportTicketsTitle,
                    subtitle: l10n.adminSupportTicketsSubtitle,
                    actions: [
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _loadTickets,
                        style: _naturalSize,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AdminFilterBar(
                    children: [
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormFieldCompat<String>(
                          initialValue: _status,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.adminSupportStatusFilter,
                            prefixIcon:
                                const Icon(Icons.filter_list_rounded, size: 18),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text(l10n.adminSupportStatusAll),
                            ),
                            for (final status in _statuses)
                              DropdownMenuItem(
                                value: status,
                                child: Text(_statusLabel(status, l10n)),
                              ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _status = value ?? '';
                              _page = 1;
                            });
                            _loadTickets();
                          },
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormFieldCompat<String>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.adminSupportCategoryFilter,
                            prefixIcon:
                                const Icon(Icons.category_outlined, size: 18),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '',
                              child: Text(l10n.adminSupportCategoryAll),
                            ),
                            for (final category in _categories)
                              DropdownMenuItem(
                                value: category,
                                child: Text(_categoryLabel(category, l10n)),
                              ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _category = value ?? '';
                              _page = 1;
                            });
                            _loadTickets();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _loadTickets)
                  else if (_tickets.isEmpty)
                    AdminEmptyState(
                      message: l10n.adminSupportNoTickets,
                      icon: Icons.support_agent_outlined,
                    )
                  else if (constraints.maxWidth >= 900)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: _buildTicketsList(l10n)),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 6,
                          child: _buildDetailsCard(context, l10n),
                        ),
                      ],
                    )
                  else ...[
                    _buildTicketsList(l10n),
                    const SizedBox(height: 16),
                    _buildDetailsCard(context, l10n),
                  ],
                  if (!_loading && _error == null && _tickets.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    AdminPaginationBar(
                      summary: l10n.adminPaginationSummary(
                        (_pagination['page'] as int?) ?? _page,
                        (_pagination['total_pages'] as int?) ?? 1,
                        (_pagination['total'] as int?) ?? _tickets.length,
                      ),
                      hasPrevious:
                          (_pagination['has_previous'] as bool?) ?? false,
                      hasNext: (_pagination['has_next'] as bool?) ?? false,
                      previousLabel: l10n.adminPaginationPrevious,
                      nextLabel: l10n.adminPaginationNext,
                      onPrevious: () {
                        setState(() => _page -= 1);
                        _loadTickets();
                      },
                      onNext: () {
                        setState(() => _page += 1);
                        _loadTickets();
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

  Widget _buildTicketsList(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, ticket) in _tickets.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _TicketRow(
            ticket: ticket,
            selected: _selectedTicket?.id == ticket.id,
            statusLabel: _statusLabel(ticket.status, l10n),
            categoryLabel: _categoryLabel(ticket.category, l10n),
            onTap: () => _openTicket(ticket.id),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsCard(BuildContext context, AppLocalizations l10n) {
    final ticket = _selectedTicket;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Widget body;
    if (ticket == null) {
      body = AdminEmptyState(
        message: l10n.adminSupportNoTicketSelected,
        icon: Icons.inbox_outlined,
      );
    } else if (_detailLoading) {
      body = const AdminLoadingState(padding: EdgeInsets.all(24));
    } else if (_detailError != null) {
      body = AdminErrorState(
        message: _detailError!,
        onRetry: () => _loadTicketDetails(ticket.id),
      );
    } else {
      final closed = ticket.status == 'closed';
      final done = closed || ticket.status == 'resolved';
      final requesterName = ticket.requester?['name']?.toString().trim() ?? '';
      final requesterEmail =
          ticket.requester?['email']?.toString() ?? ticket.email ?? '';
      final assignee = ticket.assignedAdmin?['name']?.toString().trim() ??
          ticket.assignedAdmin?['email']?.toString() ??
          '';
      final thread = ticket.thread.isNotEmpty
          ? ticket.thread
          : [
              if (ticket.message.isNotEmpty)
                AdminSupportThreadEntry(
                  id: 'message',
                  message: ticket.message,
                  authorType: 'user',
                  createdAt: ticket.createdAt,
                  author: {'email': requesterEmail},
                ),
            ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                ticket.subject,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              _StatusPill(
                status: ticket.status,
                label: _statusLabel(ticket.status, l10n),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoGrid(entries: [
            (
              l10n.adminSupportRequester,
              requesterName.isNotEmpty
                  ? '$requesterName\n$requesterEmail'
                  : (requesterEmail.isNotEmpty ? requesterEmail : '—'),
            ),
            (
              l10n.adminSupportAssignee,
              assignee.isNotEmpty ? assignee : l10n.adminSupportUnassigned,
            ),
            (
              l10n.adminSupportCategoryLabel,
              _categoryLabel(ticket.category, l10n),
            ),
            if (ticket.updatedAt != null)
              (
                l10n.adminUsersLastUpdatedMetric,
                adminDateLabel(context, ticket.updatedAt!),
              ),
          ]),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: closed ? null : _replyToTicket,
                style: _naturalSize,
                icon: const Icon(Icons.reply_rounded),
                label: Text(l10n.adminSupportReply),
              ),
              OutlinedButton.icon(
                onPressed: closed ? null : _assignToMe,
                style: _naturalSize,
                icon: const Icon(Icons.person_add_alt_outlined),
                label: Text(l10n.adminSupportAssignedToMe),
              ),
              OutlinedButton.icon(
                onPressed: done ? null : _resolveTicket,
                style: _naturalSize,
                icon: const Icon(Icons.task_alt_rounded),
                label: Text(l10n.adminSupportResolve),
              ),
              TextButton.icon(
                onPressed: closed ? null : _closeTicket,
                style: _naturalSize.merge(
                  TextButton.styleFrom(foregroundColor: scheme.error),
                ),
                icon: const Icon(Icons.lock_outline_rounded),
                label: Text(l10n.adminSupportClose),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.adminSupportThread,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (final entry in thread)
            _ThreadBubble(
              entry: entry,
              author: _threadAuthor(entry, l10n),
            ),
        ],
      );
    }
    return Container(
      key: _detailsKey,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: body,
    );
  }

  static const _statuses = ['open', 'in_progress', 'resolved', 'closed'];

  static const _categories = [
    'general_inquiry',
    'login_issue',
    'billing_issue',
    'child_content_issue',
    'technical_issue',
  ];

  String _statusLabel(String status, AppLocalizations l10n) {
    switch (status) {
      case 'open':
        return l10n.adminSupportStatusOpen;
      case 'in_progress':
        return l10n.adminSupportStatusInProgress;
      case 'resolved':
        return l10n.adminSupportStatusResolved;
      case 'closed':
        return l10n.adminSupportStatusClosed;
      default:
        return status;
    }
  }

  String _categoryLabel(String category, AppLocalizations l10n) {
    switch (category) {
      case 'login_issue':
        return l10n.supportCategoryLoginIssue;
      case 'billing_issue':
        return l10n.supportCategoryBillingIssue;
      case 'child_content_issue':
        return l10n.supportCategoryChildContentIssue;
      case 'technical_issue':
        return l10n.supportCategoryTechnicalIssue;
      default:
        return l10n.supportCategoryGeneralInquiry;
    }
  }

  String _threadAuthor(AdminSupportThreadEntry entry, AppLocalizations l10n) {
    final email = entry.author?['email']?.toString() ?? '';
    switch (entry.authorType) {
      case 'admin':
        return email.isNotEmpty ? email : l10n.adminSupportTeam;
      case 'user':
        return email.isNotEmpty ? email : l10n.adminSupportRequester;
      default:
        return l10n.adminSupportTeam;
    }
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.ticket,
    required this.selected,
    required this.statusLabel,
    required this.categoryLabel,
    required this.onTap,
  });

  final AdminSupportTicket ticket;
  final bool selected;
  final String statusLabel;
  final String categoryLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final email = ticket.requester?['email']?.toString() ?? ticket.email ?? '';
    final preview = (ticket.preview ?? ticket.message).trim();
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ticket.subject,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(status: ticket.status, label: statusLabel),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [categoryLabel, if (email.isNotEmpty) email].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                if (preview.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded,
                        size: 16, color: muted),
                    const SizedBox(width: 6),
                    Text(
                      l10n.adminSupportMessagesCount(ticket.replyCount),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    if (ticket.createdAt != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          adminDateLabel(context, ticket.createdAt!),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Labelled facts, two per row when there is room.
class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.entries});

  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      const gap = 12.0;
      final columns = constraints.maxWidth >= 420 ? 2 : 1;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: 12,
        children: [
          for (final (label, value) in entries)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

/// The requester's messages sit on the reading side, the team's on the other.
class _ThreadBubble extends StatelessWidget {
  const _ThreadBubble({required this.entry, required this.author});

  final AdminSupportThreadEntry entry;
  final String author;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fromTeam = entry.authorType != 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: fromTeam
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: 0.88,
          alignment: fromTeam
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: fromTeam
                  ? scheme.primaryContainer.withValues(alpha: 0.6)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(16),
                topEnd: const Radius.circular(16),
                bottomStart: Radius.circular(fromTeam ? 16 : 4),
                bottomEnd: Radius.circular(fromTeam ? 4 : 16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(entry.message, style: theme.textTheme.bodyMedium),
                if (entry.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    adminDateLabel(context, entry.createdAt!),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tone = switch (status) {
      'closed' => scheme.outline,
      'resolved' => scheme.secondary,
      'in_progress' => scheme.tertiary,
      _ => scheme.error,
    };
    return AdminUserPill(
      label: label,
      foreground: tone,
      background: tone.withValues(alpha: 0.12),
    );
  }
}
