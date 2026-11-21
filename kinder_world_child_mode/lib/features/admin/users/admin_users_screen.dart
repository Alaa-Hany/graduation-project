import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_parent_user.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_confirm_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_form_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _searchController = TextEditingController();
  String _status = 'all';
  int _page = 1;
  bool _loading = true;
  String? _error;
  List<AdminParentUser> _users = const [];
  Map<String, dynamic> _pagination = const {};

  List<DropdownMenuItem<String>> _planItems(AppLocalizations l10n) => [
        DropdownMenuItem(
          value: 'FREE',
          child: Text(l10n.adminPlanFree),
        ),
        DropdownMenuItem(
          value: 'PREMIUM',
          child: Text(l10n.adminPlanPremium),
        ),
        DropdownMenuItem(
          value: 'FAMILY_PLUS',
          child: Text(l10n.adminPlanFamilyPlus),
        ),
      ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response =
          await ref.read(adminManagementRepositoryProvider).fetchUsers(
                search: _searchController.text,
                status: _status,
                page: _page,
              );
      if (!mounted) return;
      setState(() {
        _users = response.items;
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

  String _describeError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final detail = data['detail'];
        if (detail is String && detail.trim().isNotEmpty) return detail;
        if (detail is Map) {
          final message = detail['message'];
          if (message is String && message.trim().isNotEmpty) return message;
          final code = detail['code'];
          if (code is String && code.trim().isNotEmpty) return code;
        }
      }
      return error.message ?? error.toString();
    }
    return error.toString();
  }

  Future<void> _showEditDialog(AdminParentUser user) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    String plan = user.plan;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AdminFormDialog(
          title: l10n.adminUsersEditTitle,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersNameField,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersEmailField,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormFieldCompat<String>(
                    initialValue: plan,
                    items: _planItems(l10n),
                    onChanged: (value) => setState(() => plan = value ?? plan),
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersPlanField,
                    ),
                  ),
                ],
              );
            },
          ),
          onSubmit: () => Navigator.pop(context, true),
        );
      },
    );

    if (saved != true) return;

    try {
      await ref.read(adminManagementRepositoryProvider).updateUser(
            user.id,
            name: nameController.text.trim(),
            email: emailController.text.trim(),
            plan: plan,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminUsersUpdatedMessage)),
      );
      await _loadUsers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminUsersActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _showCreateDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String plan = 'FREE';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AdminFormDialog(
          title: l10n.adminUsersCreateTitle,
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersNameField,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersEmailField,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersPasswordField,
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormFieldCompat<String>(
                    initialValue: plan,
                    items: _planItems(l10n),
                    onChanged: (value) => setState(() => plan = value ?? plan),
                    decoration: InputDecoration(
                      labelText: l10n.adminUsersPlanField,
                    ),
                  ),
                ],
              );
            },
          ),
          onSubmit: () => Navigator.pop(context, true),
        );
      },
    );

    if (saved != true) return;

    try {
      await ref.read(adminManagementRepositoryProvider).createUser(
            name: nameController.text.trim(),
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
            plan: plan,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminUsersCreatedMessage)),
      );
      await _loadUsers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminUsersActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _toggleEnabled(AdminParentUser user, bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAdminConfirmDialog(
      context: context,
      title: enabled ? l10n.adminUsersEnableTitle : l10n.adminUsersDisableTitle,
      message: enabled
          ? l10n.adminUsersEnableConfirm
          : l10n.adminUsersDisableConfirm,
      confirmLabel:
          enabled ? l10n.adminUsersEnableAction : l10n.adminUsersDisableAction,
    );
    if (!confirmed) return;

    await ref
        .read(adminManagementRepositoryProvider)
        .setUserEnabled(user.id, enabled);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? l10n.adminUsersEnabledMessage
              : l10n.adminUsersDisabledMessage,
        ),
      ),
    );
    await _loadUsers();
  }

  Future<void> _deleteUser(AdminParentUser user) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAdminConfirmDialog(
      context: context,
      title: l10n.adminUsersDeleteTitle,
      message: l10n.adminUsersDeleteConfirm,
      confirmLabel: l10n.adminUsersDeleteAction,
      destructive: true,
    );
    if (!confirmed) return;

    await ref.read(adminManagementRepositoryProvider).deleteUser(user.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminUsersDeletedMessage)),
    );
    await _loadUsers();
  }

  void _setStatus(String status) {
    if (status == _status) return;
    setState(() {
      _status = status;
      _page = 1;
    });
    _loadUsers();
  }

  void _openUser(AdminParentUser user) =>
      context.go('${Routes.adminUsers}/${user.id}');

  Widget _actionsFor(AdminParentUser user, bool canEdit, bool canDelete) {
    return _UserActionsMenu(
      user: user,
      canEdit: canEdit,
      canDelete: canDelete,
      onEdit: () => _showEditDialog(user),
      onToggle: () => _toggleEnabled(user, !user.isActive),
      onDelete: () => _deleteUser(user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.users.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    final theme = Theme.of(context);
    final canEdit = admin?.hasPermission('admin.users.edit') ?? false;
    final canCreate = admin?.hasPermission('admin.users.create') ?? false;
    final canDelete = admin?.hasPermission('admin.users.delete') ?? false;
    const buttonSize = Size(0, 44);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final pad = compact ? 16.0 : 24.0;
        return SingleChildScrollView(
          padding: EdgeInsets.all(pad),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: l10n.adminUsersTitle,
                    subtitle: l10n.adminUsersSubtitle,
                    actions: [
                      if (canCreate)
                        FilledButton.icon(
                          onPressed: _showCreateDialog,
                          style:
                              FilledButton.styleFrom(minimumSize: buttonSize),
                          icon: const Icon(Icons.person_add_alt_1_rounded,
                              size: 18),
                          label: Text(l10n.adminUsersCreateAction),
                        ),
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _loadUsers,
                        style:
                            OutlinedButton.styleFrom(minimumSize: buttonSize),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: compact ? double.infinity : 320,
                            child: TextField(
                              controller: _searchController,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: l10n.adminUsersSearchLabel,
                                prefixIcon:
                                    const Icon(Icons.search_rounded, size: 20),
                                isDense: true,
                              ),
                              onSubmitted: (_) {
                                _page = 1;
                                _loadUsers();
                              },
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final (value, label) in [
                                ('all', l10n.adminUsersStatusAll),
                                ('active', l10n.adminUsersStatusActive),
                                ('disabled', l10n.adminUsersStatusDisabled),
                              ])
                                ChoiceChip(
                                  label: Text(label),
                                  selected: _status == value,
                                  onSelected: (_) => _setStatus(value),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _loadUsers)
                  else if (_users.isEmpty)
                    AdminEmptyState(
                      message: l10n.adminUsersEmpty,
                      icon: Icons.person_search_outlined,
                    )
                  else if (compact)
                    Column(
                      children: [
                        for (final user in _users)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _UserCard(
                              user: user,
                              onOpen: () => _openUser(user),
                              actions: _actionsFor(user, canEdit, canDelete),
                            ),
                          ),
                      ],
                    )
                  else
                    AdminDataTableCard(
                      // Fill the card; scroll sideways only below this.
                      minTableWidth:
                          (constraints.maxWidth - pad * 2).clamp(0.0, 1100.0),
                      columns: [
                        DataColumn(label: Text(l10n.adminUsersNameColumn)),
                        DataColumn(label: Text(l10n.adminUsersPlanColumn)),
                        DataColumn(
                          label: Text(l10n.adminUsersChildrenColumn),
                          numeric: true,
                        ),
                        DataColumn(label: Text(l10n.adminUsersStatusColumn)),
                        DataColumn(label: Text(l10n.adminUsersActionsColumn)),
                      ],
                      rows: [
                        for (final user in _users)
                          DataRow(
                            cells: [
                              DataCell(
                                _NameBlock(user: user),
                                onTap: () => _openUser(user),
                              ),
                              DataCell(AdminUserPlanPill(plan: user.plan)),
                              DataCell(
                                Text(
                                  '${user.childCount}',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              DataCell(
                                AdminUserStatusPill(isActive: user.isActive),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _openUser(user),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 18,
                                      ),
                                      label: Text(l10n.adminUsersViewAction),
                                    ),
                                    _actionsFor(user, canEdit, canDelete),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  if (!_loading &&
                      _error == null &&
                      (_users.isNotEmpty || _page > 1)) ...[
                    const SizedBox(height: 16),
                    AdminPaginationBar(
                      summary: l10n.adminPaginationSummary(
                        (_pagination['page'] as int?) ?? _page,
                        (_pagination['total_pages'] as int?) ?? 1,
                        (_pagination['total'] as int?) ?? _users.length,
                      ),
                      hasPrevious:
                          (_pagination['has_previous'] as bool?) ?? false,
                      hasNext: (_pagination['has_next'] as bool?) ?? false,
                      previousLabel: l10n.adminPaginationPrevious,
                      nextLabel: l10n.adminPaginationNext,
                      onPrevious: () {
                        setState(() => _page -= 1);
                        _loadUsers();
                      },
                      onNext: () {
                        setState(() => _page += 1);
                        _loadUsers();
                      },
                    ),
                  ],
                  // Keeps the last card clear of the bottom edge.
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

/// Name over e-mail. The address reads left to right on an Arabic page.
class _NameBlock extends StatelessWidget {
  const _NameBlock({required this.user});

  final AdminParentUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final hasName = user.name.trim().isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdminUserAvatar(user: user),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasName ? user.name : l10n.notAvailable,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: hasName
                      ? null
                      : theme.colorScheme.onSurface
                          .withValuesCompat(alpha: 0.5),
                ),
              ),
              Text(
                user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: rtl ? TextAlign.right : TextAlign.left,
                style: theme.textTheme.bodySmall?.copyWith(
                  color:
                      theme.colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Phone layout: one tappable card per parent.
class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.onOpen,
    required this.actions,
  });

  final AdminParentUser user;
  final VoidCallback onOpen;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _NameBlock(user: user)),
                  actions,
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AdminUserStatusPill(isActive: user.isActive),
                  AdminUserPlanPill(plan: user.plan),
                  AdminUserPill(
                    icon: Icons.child_care_rounded,
                    label:
                        '${l10n.adminUsersChildrenColumn} ${user.childCount}',
                    foreground: colorScheme.onSurfaceVariant,
                    background: colorScheme.surfaceContainerHighest,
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

/// Edit, enable/disable and delete behind one labelled menu, instead of a
/// row of bare icons.
class _UserActionsMenu extends StatelessWidget {
  const _UserActionsMenu({
    required this.user,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final AdminParentUser user;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    PopupMenuItem<VoidCallback> item(
      VoidCallback action,
      IconData icon,
      String label, {
      Color? color,
      bool enabled = true,
    }) {
      return PopupMenuItem<VoidCallback>(
        value: action,
        enabled: enabled,
        child: Row(
          children: [
            Icon(icon, size: 20, color: enabled ? color : null),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: enabled ? color : null)),
          ],
        ),
      );
    }

    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.moreActions,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        item(onEdit, Icons.edit_outlined, l10n.edit, enabled: canEdit),
        user.isActive
            ? item(
                onToggle,
                Icons.block_outlined,
                l10n.adminUsersDisableAction,
                color: colorScheme.error,
              )
            : item(
                onToggle,
                Icons.check_circle_outline,
                l10n.adminUsersEnableAction,
                color: colorScheme.primary,
              ),
        if (canDelete)
          item(
            onDelete,
            Icons.delete_outline,
            l10n.adminUsersDeleteAction,
            color: colorScheme.error,
          ),
      ],
    );
  }
}
