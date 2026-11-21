import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_child_record.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/children/admin_child_badges.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_confirm_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_form_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';
import 'package:kinder_world/router.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminChildrenScreen extends ConsumerStatefulWidget {
  const AdminChildrenScreen({super.key});

  @override
  ConsumerState<AdminChildrenScreen> createState() =>
      _AdminChildrenScreenState();
}

class _AdminChildrenScreenState extends ConsumerState<AdminChildrenScreen> {
  final _parentIdController = TextEditingController();
  final _ageController = TextEditingController();
  int _page = 1;
  bool? _active;
  bool _loading = true;
  String? _error;
  List<AdminChildRecord> _children = const [];
  Map<String, dynamic> _pagination = const {};

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  @override
  void dispose() {
    _parentIdController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response =
          await ref.read(adminManagementRepositoryProvider).fetchChildren(
                parentId: _parentIdController.text.trim(),
                age: _ageController.text.trim(),
                active: _active,
                page: _page,
              );
      if (!mounted) return;
      setState(() {
        _children = response.items;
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
    _loadChildren();
  }

  void _setActive(bool? value) {
    if (value == _active) return;
    setState(() {
      _active = value;
      _page = 1;
    });
    _loadChildren();
  }

  void _openChild(AdminChildRecord child) =>
      context.go('${Routes.adminChildren}/${child.id}');

  Future<void> _edit(AdminChildRecord child) async {
    final l10n = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController(text: child.name);
    final ageCtrl = TextEditingController(text: child.age?.toString() ?? '');
    final avatarCtrl = TextEditingController(text: child.avatar ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AdminFormDialog(
        title: l10n.adminChildrenEditTitle,
        submitLabel: l10n.save,
        onSubmit: () => Navigator.of(ctx).pop(true),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.adminChildrenNameField,
                prefixIcon: const Icon(Icons.person_outline_rounded),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ageCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.adminChildrenAgeField,
                prefixIcon: const Icon(Icons.cake_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: avatarCtrl,
              decoration: InputDecoration(
                labelText: l10n.adminChildrenAvatarField,
                prefixIcon: const Icon(Icons.image_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final updated =
          await ref.read(adminManagementRepositoryProvider).updateChild(
                child.id,
                name: nameCtrl.text.trim(),
                age: ageCtrl.text.trim(),
                avatar: avatarCtrl.text.trim(),
              );
      if (!mounted) return;
      setState(() {
        final idx = _children.indexWhere((c) => c.id == updated.id);
        if (idx != -1) {
          _children = List.of(_children)..[idx] = updated;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminChildrenUpdatedMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _deactivate(AdminChildRecord child) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAdminConfirmDialog(
      context: context,
      title: l10n.adminChildrenDeactivateTitle,
      message: l10n.adminChildrenDeactivateConfirm,
      confirmLabel: l10n.adminChildrenDeactivateAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      final updated = await ref
          .read(adminManagementRepositoryProvider)
          .deactivateChild(child.id);
      if (!mounted) return;
      setState(() {
        final idx = _children.indexWhere((c) => c.id == updated.id);
        if (idx != -1) {
          _children = List.of(_children)..[idx] = updated;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminChildrenDeactivatedMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _delete(AdminChildRecord child) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAdminConfirmDialog(
      context: context,
      title: l10n.adminChildrenDeleteTitle,
      message: l10n.adminChildrenDeleteConfirm,
      confirmLabel: l10n.adminChildrenDeleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(adminManagementRepositoryProvider).deleteChild(child.id);
      if (!mounted) return;
      setState(() {
        _children = _children.where((item) => item.id != child.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminChildrenDeletedMessage)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Widget? _actionsFor(AdminChildRecord child, bool canEdit, bool canDelete) {
    if (!canEdit && !canDelete) return null;
    return _ChildActionsMenu(
      child: child,
      canEdit: canEdit,
      canDelete: canDelete,
      onEdit: () => _edit(child),
      onDeactivate: () => _deactivate(child),
      onDelete: () => _delete(child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.children.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    final theme = Theme.of(context);
    final canEdit = admin?.hasPermission('admin.children.edit') ?? false;
    final canDelete = admin?.hasPermission('admin.children.delete') ?? false;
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
                    title: l10n.adminChildrenTitle,
                    subtitle: l10n.adminChildrenSubtitle,
                    actions: [
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _loadChildren,
                        style:
                            OutlinedButton.styleFrom(minimumSize: buttonSize),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _FilterCard(
                    compact: compact,
                    parentIdController: _parentIdController,
                    ageController: _ageController,
                    active: _active,
                    onActiveChanged: _setActive,
                    onApply: _applyFilters,
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _loadChildren)
                  else if (_children.isEmpty)
                    AdminEmptyState(
                      message: l10n.adminChildrenNoChildren,
                      icon: Icons.child_care_outlined,
                    )
                  else if (compact)
                    Column(
                      children: [
                        for (final child in _children)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ChildCard(
                              child: child,
                              onOpen: () => _openChild(child),
                              actions: _actionsFor(child, canEdit, canDelete),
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
                        DataColumn(label: Text(l10n.adminChildrenNameColumn)),
                        DataColumn(
                          label: Text(l10n.adminChildrenParentColumn),
                        ),
                        DataColumn(
                          label: Text(l10n.adminChildrenAgeColumn),
                          numeric: true,
                        ),
                        DataColumn(
                          label: Text(l10n.adminChildrenStatusColumn),
                        ),
                        DataColumn(
                          label: Text(l10n.adminChildrenActionsColumn),
                        ),
                      ],
                      rows: [
                        for (final child in _children)
                          DataRow(
                            cells: [
                              DataCell(
                                _NameBlock(child: child),
                                onTap: () => _openChild(child),
                              ),
                              DataCell(_ParentBlock(child: child)),
                              DataCell(
                                Text(
                                  child.age?.toString() ?? '–',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              DataCell(
                                AdminUserStatusPill(isActive: child.isActive),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _openChild(child),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 18,
                                      ),
                                      label: Text(l10n.adminUsersViewAction),
                                    ),
                                    if (_actionsFor(child, canEdit, canDelete)
                                        case final menu?)
                                      menu,
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  if (!_loading &&
                      _error == null &&
                      (_children.isNotEmpty || _page > 1)) ...[
                    const SizedBox(height: 16),
                    AdminPaginationBar(
                      summary: l10n.adminPaginationSummary(
                        (_pagination['page'] as int?) ?? _page,
                        (_pagination['total_pages'] as int?) ?? 1,
                        (_pagination['total'] as int?) ?? _children.length,
                      ),
                      hasPrevious:
                          (_pagination['has_previous'] as bool?) ?? false,
                      hasNext: (_pagination['has_next'] as bool?) ?? false,
                      previousLabel: l10n.adminPaginationPrevious,
                      nextLabel: l10n.adminPaginationNext,
                      onPrevious: () {
                        setState(() => _page -= 1);
                        _loadChildren();
                      },
                      onNext: () {
                        setState(() => _page += 1);
                        _loadChildren();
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

/// Parent id and age as two short fields, status as chips, one apply button.
class _FilterCard extends StatelessWidget {
  const _FilterCard({
    required this.compact,
    required this.parentIdController,
    required this.ageController,
    required this.active,
    required this.onActiveChanged,
    required this.onApply,
  });

  final bool compact;
  final TextEditingController parentIdController;
  final TextEditingController ageController;
  final bool? active;
  final ValueChanged<bool?> onActiveChanged;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget field(
      TextEditingController controller,
      String hint,
      IconData icon,
    ) {
      return TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          isDense: true,
        ),
        onSubmitted: (_) => onApply(),
      );
    }

    final parentField = field(
      parentIdController,
      l10n.adminChildrenParentFilter,
      Icons.person_search_outlined,
    );
    final ageField = field(
      ageController,
      l10n.adminChildrenAgeFilter,
      Icons.cake_outlined,
    );
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (value, label) in [
          (null, l10n.adminUsersStatusAll),
          (true, l10n.adminUsersStatusActive),
          (false, l10n.adminUsersStatusDisabled),
        ])
          ChoiceChip(
            label: Text(label),
            selected: active == value,
            onSelected: (_) => onActiveChanged(value),
          ),
      ],
    );
    final apply = FilledButton.icon(
      onPressed: onApply,
      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
      icon: const Icon(Icons.search_rounded, size: 18),
      label: Text(l10n.adminAuditApplyFilters),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(flex: 3, child: parentField),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: ageField),
                    ],
                  ),
                  const SizedBox(height: 12),
                  chips,
                  const SizedBox(height: 12),
                  apply,
                ],
              )
            : Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: 220, child: parentField),
                  SizedBox(width: 140, child: ageField),
                  chips,
                  apply,
                ],
              ),
      ),
    );
  }
}

/// Avatar and name; the parent sits under the name on a phone.
class _NameBlock extends StatelessWidget {
  const _NameBlock({required this.child, this.showParent = false});

  final AdminChildRecord child;
  final bool showParent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasName = child.name.trim().isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdminChildAvatar(name: child.name),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasName ? child.name : l10n.notAvailable,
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
              if (showParent)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.family_restroom_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurface
                          .withValuesCompat(alpha: 0.55),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        adminChildParentLabel(child, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValuesCompat(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Parent name over e-mail. The address reads left to right on an Arabic
/// page.
class _ParentBlock extends StatelessWidget {
  const _ParentBlock({required this.child});

  final AdminChildRecord child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final email = adminChildParentEmail(child);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          adminChildParentLabel(child, l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        if (email != null)
          Text(
            email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            textAlign: rtl ? TextAlign.right : TextAlign.left,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValuesCompat(alpha: 0.6),
            ),
          ),
      ],
    );
  }
}

/// Phone layout: one tappable card per child.
class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.onOpen,
    required this.actions,
  });

  final AdminChildRecord child;
  final VoidCallback onOpen;
  final Widget? actions;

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
          padding: EdgeInsetsDirectional.fromSTEB(
            14,
            12,
            actions == null ? 14 : 4,
            14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _NameBlock(child: child, showParent: true)),
                  if (actions != null) actions!,
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AdminUserStatusPill(isActive: child.isActive),
                  if (child.age != null)
                    AdminUserPill(
                      icon: Icons.cake_outlined,
                      label: '${l10n.adminChildrenAgeColumn} ${child.age}',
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

/// Edit, deactivate and delete behind one labelled menu.
class _ChildActionsMenu extends StatelessWidget {
  const _ChildActionsMenu({
    required this.child,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDeactivate,
    required this.onDelete,
  });

  final AdminChildRecord child;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;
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
        if (canEdit) item(onEdit, Icons.edit_outlined, l10n.edit),
        if (canDelete) ...[
          // Deactivating is one way here; the API has no re-activate.
          item(
            onDeactivate,
            Icons.block_outlined,
            l10n.adminChildrenDeactivateAction,
            color: colorScheme.error,
            enabled: child.isActive,
          ),
          item(
            onDelete,
            Icons.delete_outline,
            l10n.adminChildrenDeleteAction,
            color: colorScheme.error,
          ),
        ],
      ],
    );
  }
}
