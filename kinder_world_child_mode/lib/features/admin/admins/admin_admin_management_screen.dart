import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_rbac_models.dart';
import 'package:kinder_world/core/models/admin_user.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_filter_bar.dart';
import 'package:kinder_world/features/admin/shared/admin_form_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/shared/admin_table_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminAdminManagementScreen extends ConsumerStatefulWidget {
  const AdminAdminManagementScreen({super.key});

  @override
  ConsumerState<AdminAdminManagementScreen> createState() =>
      _AdminAdminManagementScreenState();
}

class _AdminAdminManagementScreenState
    extends ConsumerState<AdminAdminManagementScreen> {
  bool _loadingUsers = true;
  bool _loadingRoles = true;
  bool _adminDetailLoading = false;
  bool _roleDetailLoading = false;
  String? _usersError;
  String? _rolesError;
  String? _adminDetailError;
  String? _roleDetailError;

  List<AdminUser> _adminUsers = const [];
  Map<String, dynamic> _adminPagination = const {};
  AdminUser? _selectedAdmin;
  String _search = '';
  String _status = 'all';
  int _page = 1;

  List<AdminRoleRecord> _roles = const [];
  AdminRoleRecord? _selectedRole;
  AdminPermissionsPayload? _permissionsPayload;

  /// The ticks on the open role, saved only when the admin presses Save.
  Set<int> _draftPermissionIds = {};

  int _tab = 0;
  bool _compact = false;
  final _adminDetailsKey = GlobalKey();
  final _roleDetailsKey = GlobalKey();

  // Buttons take the theme's full width; let them keep their own size.
  static final _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadRoles();
  }

  Set<int> _permissionIdsOf(AdminRoleRecord? role) {
    final payload = _permissionsPayload;
    if (role == null || payload == null) return {};
    return {
      for (final permission in payload.items)
        if (role.permissions.contains(permission.name)) permission.id,
    };
  }

  String? _roleDescription(AdminRoleRecord role, AppLocalizations l10n) {
    final known = l10n.adminRoleDescription(role.name);
    if (known != null) return known;
    return role.description.trim().isEmpty ? null : role.description;
  }

  Future<void> _loadUsers({int? selectId}) async {
    setState(() {
      _loadingUsers = true;
      _usersError = null;
      _adminDetailError = null;
    });
    try {
      final repository = ref.read(adminManagementRepositoryProvider);
      final response = await repository.fetchAdminUsers(
        search: _search,
        status: _status,
        page: _page,
      );
      AdminUser? selected;
      final targetId = selectId ?? _selectedAdmin?.id;
      if (targetId != null) {
        for (final item in response.items) {
          if (item.id == targetId) {
            selected = item;
            break;
          }
        }
      }
      selected ??= response.items.isNotEmpty ? response.items.first : null;
      if (!mounted) return;
      setState(() {
        _adminUsers = response.items;
        _adminPagination = response.pagination;
        _selectedAdmin = selected;
        _loadingUsers = false;
        _adminDetailLoading = false;
      });
      if (selected != null) {
        await _selectAdmin(selected.id, quiet: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _usersError = e.toString();
        _loadingUsers = false;
        _adminDetailLoading = false;
      });
    }
  }

  Future<void> _loadRoles({int? selectId}) async {
    setState(() {
      _loadingRoles = true;
      _rolesError = null;
      _roleDetailError = null;
    });
    try {
      final repository = ref.read(adminManagementRepositoryProvider);
      final results = await Future.wait<Object?>([
        repository.fetchRoles(),
        repository.fetchPermissions(),
      ]);
      final roles = results[0] as List<AdminRoleRecord>;
      final permissions = results[1] as AdminPermissionsPayload;
      AdminRoleRecord? selected;
      final targetId = selectId ?? _selectedRole?.id;
      if (targetId != null) {
        for (final item in roles) {
          if (item.id == targetId) {
            selected = item;
            break;
          }
        }
      }
      selected ??= roles.isNotEmpty ? roles.first : null;
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _permissionsPayload = permissions;
        _selectedRole = selected;
        _draftPermissionIds = _permissionIdsOf(selected);
        _loadingRoles = false;
        _roleDetailLoading = false;
      });
      if (selected != null) {
        await _selectRole(selected.id, quiet: true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _rolesError = e.toString();
        _loadingRoles = false;
        _roleDetailLoading = false;
      });
    }
  }

  void _refreshAll() {
    _loadUsers();
    _loadRoles();
  }

  Future<void> _selectAdmin(int adminUserId, {bool quiet = false}) async {
    final placeholder = _adminUsers.cast<AdminUser?>().firstWhere(
          (item) => item?.id == adminUserId,
          orElse: () => _selectedAdmin,
        );
    setState(() {
      _selectedAdmin = placeholder;
      _adminDetailLoading = true;
      _adminDetailError = null;
      if (!quiet) {
        _usersError = null;
      }
    });
    try {
      final admin = await ref
          .read(adminManagementRepositoryProvider)
          .fetchAdminUserDetail(adminUserId);
      if (!mounted) return;
      setState(() {
        _selectedAdmin = admin;
        _adminDetailLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _adminDetailError = e.toString();
        _adminDetailLoading = false;
      });
    }
  }

  Future<void> _selectRole(int roleId, {bool quiet = false}) async {
    final placeholder = _roles.cast<AdminRoleRecord?>().firstWhere(
          (item) => item?.id == roleId,
          orElse: () => _selectedRole,
        );
    setState(() {
      _selectedRole = placeholder;
      _draftPermissionIds = _permissionIdsOf(placeholder);
      _roleDetailLoading = true;
      _roleDetailError = null;
      if (!quiet) {
        _rolesError = null;
      }
    });
    try {
      final role = await ref
          .read(adminManagementRepositoryProvider)
          .fetchRoleDetail(roleId);
      if (!mounted) return;
      setState(() {
        _selectedRole = role;
        _draftPermissionIds = _permissionIdsOf(role);
        _roleDetailLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _roleDetailError = e.toString();
        _roleDetailLoading = false;
      });
    }
  }

  /// On a phone the details sit under the list, so bring them into view.
  Future<void> _reveal(GlobalKey key) async {
    if (!mounted || !_compact) return;
    final target = key.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openAdmin(int adminUserId) async {
    await _selectAdmin(adminUserId);
    await _reveal(_adminDetailsKey);
  }

  Future<void> _openRole(int roleId) async {
    await _selectRole(roleId);
    await _reveal(_roleDetailsKey);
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

  Future<void> _showCreateAdminDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final selectedRoleIds = <int>{};
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              insetPadding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
                vertical: 24,
              ),
              title: Text(l10n.adminAdminsCreateTitle),
              content: SizedBox(
                width: adminResponsiveDialogWidth(
                  context,
                  preferredWidth: 520,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: l10n.adminAdminsNameField,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: l10n.adminAdminsEmailField,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.adminAdminsPasswordField,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.adminAdminsInitialRolesLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      ..._roles.map(
                        (role) {
                          final description = _roleDescription(role, l10n);
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: selectedRoleIds.contains(role.id),
                            title: Text(adminRoleLabel(role.name, l10n)),
                            subtitle:
                                description == null ? null : Text(description),
                            onChanged: (value) {
                              setDialogState(() {
                                if (value ?? false) {
                                  selectedRoleIds.add(role.id);
                                } else {
                                  selectedRoleIds.remove(role.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.adminAdminsCreateAction),
                ),
              ],
            ),
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final created =
          await ref.read(adminManagementRepositoryProvider).createAdminUser(
                email: emailController.text.trim(),
                password: passwordController.text.trim(),
                name: nameController.text.trim(),
                roleIds: selectedRoleIds.toList(),
              );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsCreatedMessage,
          ),
        ),
      );
      await _loadUsers(selectId: created.id);
      await _loadRoles();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _showEditAdminDialog(AdminUser adminUser) async {
    final l10n = AppLocalizations.of(context)!;
    final emailController = TextEditingController(text: adminUser.email);
    final nameController = TextEditingController(text: adminUser.name);
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
              vertical: 24,
            ),
            title: Text(l10n.adminAdminsEditTitle),
            content: SizedBox(
              width: adminResponsiveDialogWidth(
                context,
                preferredWidth: 440,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsNameField,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsEmailField,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsPasswordField,
                        helperText: l10n.adminAdminsPasswordHelper,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.save),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final updated =
          await ref.read(adminManagementRepositoryProvider).updateAdminUser(
                adminUser.id,
                email: emailController.text.trim(),
                name: nameController.text.trim(),
                password: passwordController.text.trim(),
              );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsUpdatedMessage,
          ),
        ),
      );
      await _loadUsers(selectId: updated.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _setAdminEnabled(AdminUser adminUser, bool enabled) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              enabled
                  ? l10n.adminAdminsEnableTitle
                  : l10n.adminAdminsDisableTitle,
            ),
            content: Text(
              enabled
                  ? l10n.adminAdminsEnableConfirm
                  : l10n.adminAdminsDisableConfirm,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: enabled
                    ? null
                    : FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  enabled
                      ? l10n.adminAdminsEnableAction
                      : l10n.adminAdminsDisableAction,
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final updated = await ref
          .read(adminManagementRepositoryProvider)
          .setAdminUserEnabled(adminUser.id, enabled);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? l10n.adminAdminsEnabledMessage
                : l10n.adminAdminsDisabledMessage,
          ),
        ),
      );
      await _loadUsers(selectId: updated.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _showAssignRoleDialog(AdminUser adminUser) async {
    final l10n = AppLocalizations.of(context)!;
    final availableRoles =
        _roles.where((role) => !adminUser.roles.contains(role.name)).toList();
    if (availableRoles.isEmpty) return;
    int selectedRoleId = availableRoles.first.id;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
              title: Text(l10n.adminAdminsAssignRoleTitle),
              content: DropdownButtonFormFieldCompat<int>(
                initialValue: selectedRoleId,
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: availableRoles
                    .map(
                      (role) => DropdownMenuItem<int>(
                        value: role.id,
                        child: Text(adminRoleLabel(role.name, l10n)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setDialogState(
                    () => selectedRoleId = value ?? selectedRoleId),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    l10n.adminAdminsAssignRoleAction,
                  ),
                ),
              ],
            ),
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final updated = await ref
          .read(adminManagementRepositoryProvider)
          .assignAdminRole(adminUser.id, selectedRoleId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsRoleAssignedMessage,
          ),
        ),
      );
      await _loadUsers(selectId: updated.id);
      await _loadRoles();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _removeRole(AdminUser adminUser, AdminRoleRecord role) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.adminAdminsRemoveRoleTitle),
            content: Text(
              l10n.adminAdminsRemoveRoleConfirm(
                  adminRoleLabel(role.name, l10n)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  l10n.adminAdminsRemoveRoleAction,
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final updated = await ref
          .read(adminManagementRepositoryProvider)
          .removeAdminRole(adminUser.id, role.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsRoleRemovedMessage,
          ),
        ),
      );
      await _loadUsers(selectId: updated.id);
      await _loadRoles();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _showCreateRoleDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
              vertical: 24,
            ),
            title: Text(l10n.adminAdminsCreateRoleTitle),
            content: SizedBox(
              width: adminResponsiveDialogWidth(
                context,
                preferredWidth: 440,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsRoleNameField,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsRoleDescriptionField,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  l10n.adminAdminsCreateRoleAction,
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final created =
          await ref.read(adminManagementRepositoryProvider).createRole(
                name: nameController.text.trim(),
                description: descriptionController.text.trim(),
              );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsRoleCreatedMessage,
          ),
        ),
      );
      await _loadRoles(selectId: created.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _showEditRoleDialog(AdminRoleRecord role) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: role.name);
    final descriptionController = TextEditingController(text: role.description);
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
              vertical: 24,
            ),
            title: Text(l10n.adminAdminsEditRoleTitle),
            content: SizedBox(
              width: adminResponsiveDialogWidth(
                context,
                preferredWidth: 440,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsRoleNameField,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAdminsRoleDescriptionField,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.save),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      final updated =
          await ref.read(adminManagementRepositoryProvider).updateRole(
                role.id,
                name: nameController.text.trim(),
                description: descriptionController.text.trim(),
              );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsRoleUpdatedMessage,
          ),
        ),
      );
      await _loadRoles(selectId: updated.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  Future<void> _saveRolePermissions(
    AdminRoleRecord role,
    Set<int> permissionIds,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final updated = await ref
          .read(adminManagementRepositoryProvider)
          .updateRolePermissions(role.id, permissionIds.toList());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.adminAdminsPermissionsUpdatedMessage,
          ),
        ),
      );
      await _loadRoles(selectId: updated.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminAdminsActionFailedMessage(_describeError(e))),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentAdmin = ref.watch(currentAdminProvider);
    if (!(currentAdmin?.hasPermission('admin.admins.manage') ?? false)) {
      return const AdminPermissionPlaceholder();
    }
    final l10n = AppLocalizations.of(context)!;
    final busy = _loadingUsers || _loadingRoles;
    return DefaultTabController(
      length: 2,
      initialIndex: _tab,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _compact = constraints.maxWidth < 760;
          final wide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            padding: EdgeInsets.all(_compact ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminPageHeader(
                      title: l10n.adminAdminsTitle,
                      subtitle: l10n.adminAdminsSubtitle,
                      actions: [
                        if (_tab == 0)
                          FilledButton.icon(
                            onPressed: _showCreateAdminDialog,
                            style: _naturalSize,
                            icon: const Icon(Icons.person_add_alt_1_rounded,
                                size: 18),
                            label: Text(l10n.adminAdminsCreateAction),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _showCreateRoleDialog,
                            style: _naturalSize,
                            icon: const Icon(Icons.add_moderator_outlined,
                                size: 18),
                            label: Text(l10n.adminAdminsCreateRoleAction),
                          ),
                        OutlinedButton.icon(
                          onPressed: busy ? null : _refreshAll,
                          style: _naturalSize,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(l10n.adminRefreshTooltip),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TabBar(
                        isScrollable: true,
                        onTap: (index) => setState(() => _tab = index),
                        tabs: [
                          Tab(text: l10n.adminAdminsUsersTab),
                          Tab(text: l10n.adminAdminsRolesTab),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_tab == 0)
                      ..._buildUsersTab(context, l10n, currentAdmin, wide)
                    else
                      ..._buildRolesTab(context, l10n, wide),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildUsersTab(
    BuildContext context,
    AppLocalizations l10n,
    AdminUser? currentAdmin,
    bool wide,
  ) {
    // On a phone the bar stacks its fields; let each take the bar's width.
    final searchWidth = _compact ? double.infinity : 280.0;
    final fieldWidth = _compact ? double.infinity : 200.0;
    final fieldDecoration = InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
    final Widget body;
    if (_loadingUsers) {
      body = const AdminLoadingState();
    } else if (_usersError != null) {
      body = AdminErrorState(message: _usersError!, onRetry: _loadUsers);
    } else if (_adminUsers.isEmpty) {
      body = AdminEmptyState(
        message: l10n.adminAdminsNoItems,
        icon: Icons.manage_accounts_outlined,
      );
    } else {
      final list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, adminUser) in _adminUsers.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            _AdminRow(
              admin: adminUser,
              isYou: currentAdmin?.id == adminUser.id,
              selected: _selectedAdmin?.id == adminUser.id,
              onTap: () => _openAdmin(adminUser.id),
            ),
          ],
        ],
      );
      final detail = _buildAdminDetail(context, l10n, currentAdmin);
      body = wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: list),
                const SizedBox(width: 16),
                Expanded(flex: 6, child: detail),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [list, const SizedBox(height: 16), detail],
            );
    }
    return [
      AdminFilterBar(
        children: [
          SizedBox(
            width: searchWidth,
            child: TextFormField(
              initialValue: _search,
              textInputAction: TextInputAction.search,
              decoration: fieldDecoration.copyWith(
                hintText: l10n.adminAdminsSearchLabel,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
              ),
              onFieldSubmitted: (value) {
                setState(() {
                  _search = value.trim();
                  _page = 1;
                });
                _loadUsers();
              },
            ),
          ),
          SizedBox(
            width: fieldWidth,
            child: DropdownButtonFormFieldCompat<String>(
              initialValue: _status,
              isExpanded: true,
              isDense: true,
              decoration: fieldDecoration.copyWith(
                labelText: l10n.adminAdminsStatusFilter,
              ),
              items: [
                DropdownMenuItem(
                  value: 'all',
                  child: Text(l10n.adminUsersStatusAll),
                ),
                DropdownMenuItem(
                  value: 'active',
                  child: Text(l10n.adminUsersStatusActive),
                ),
                DropdownMenuItem(
                  value: 'disabled',
                  child: Text(l10n.adminUsersStatusDisabled),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _status = value ?? 'all';
                  _page = 1;
                });
                _loadUsers();
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      body,
      if (!_loadingUsers && _usersError == null && _adminUsers.isNotEmpty) ...[
        const SizedBox(height: 16),
        AdminPaginationBar(
          summary: l10n.adminPaginationSummary(
            (_adminPagination['page'] as int?) ?? _page,
            (_adminPagination['total_pages'] as int?) ?? 1,
            (_adminPagination['total'] as int?) ?? _adminUsers.length,
          ),
          hasPrevious: (_adminPagination['has_previous'] as bool?) ?? false,
          hasNext: (_adminPagination['has_next'] as bool?) ?? false,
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
    ];
  }

  Widget _detailFrame(BuildContext context, GlobalKey key, Widget child) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: key,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }

  Widget _buildAdminDetail(
    BuildContext context,
    AppLocalizations l10n,
    AdminUser? currentAdmin,
  ) {
    final adminUser = _selectedAdmin;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Widget body;
    if (adminUser == null) {
      body = AdminEmptyState(
        message: l10n.adminAdminsNoSelection,
        icon: Icons.manage_accounts_outlined,
      );
    } else if (_adminDetailLoading) {
      body = const AdminLoadingState(padding: EdgeInsets.all(24));
    } else if (_adminDetailError != null) {
      body = AdminErrorState(
        message: _adminDetailError!,
        onRetry: () => _selectAdmin(adminUser.id),
      );
    } else {
      final isYou = currentAdmin?.id == adminUser.id;
      final hasName = adminUser.name.trim().isNotEmpty;
      final canAssign =
          _roles.any((role) => !adminUser.roles.contains(role.name));
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Avatar(name: adminUser.name, email: adminUser.email, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasName ? adminUser.name : adminUser.email,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (hasName)
                      Text(
                        adminUser.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AdminUserStatusPill(isActive: adminUser.isActive),
              if (isYou) _YouPill(label: l10n.adminAdminsYou),
            ],
          ),
          if (adminUser.createdAt != null || adminUser.updatedAt != null) ...[
            const SizedBox(height: 16),
            _InfoGrid(entries: [
              if (adminUser.createdAt != null)
                (
                  l10n.adminAdminsAddedOn,
                  adminDateLabel(context, adminUser.createdAt!,
                      withTime: false),
                ),
              if (adminUser.updatedAt != null)
                (
                  l10n.adminAdminsUpdatedOn,
                  adminDateLabel(context, adminUser.updatedAt!),
                ),
            ]),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showEditAdminDialog(adminUser),
                style: _naturalSize,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l10n.adminAdminsEditAction),
              ),
              if (adminUser.isActive)
                TextButton.icon(
                  onPressed: () => _setAdminEnabled(adminUser, false),
                  style: _naturalSize.merge(
                    TextButton.styleFrom(foregroundColor: scheme.error),
                  ),
                  icon: const Icon(Icons.block_rounded, size: 18),
                  label: Text(l10n.adminAdminsDisableAction),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => _setAdminEnabled(adminUser, true),
                  style: _naturalSize,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(l10n.adminAdminsEnableAction),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle(
            title: l10n.adminAdminsRolesSection,
            count: adminUser.roles.length,
          ),
          const SizedBox(height: 10),
          if (adminUser.roles.isEmpty)
            Text(
              l10n.adminAdminsNoRoles,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final roleName in adminUser.roles)
                  Builder(builder: (context) {
                    final role = _roles.cast<AdminRoleRecord?>().firstWhere(
                          (item) => item?.name == roleName,
                          orElse: () => null,
                        );
                    return InputChip(
                      avatar: Icon(Icons.shield_outlined,
                          size: 16, color: scheme.primary),
                      label: Text(adminRoleLabel(roleName, l10n)),
                      deleteButtonTooltipMessage:
                          l10n.adminAdminsRemoveRoleAction,
                      onDeleted: role == null
                          ? null
                          : () => _removeRole(adminUser, role),
                    );
                  }),
              ],
            ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed:
                  canAssign ? () => _showAssignRoleDialog(adminUser) : null,
              style: _naturalSize,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.adminAdminsAssignRoleAction),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: l10n.adminAdminsPermissionsSection),
          const SizedBox(height: 10),
          _PermissionSummary(
            names: adminUser.permissions,
            all: _permissionsPayload?.items,
          ),
          if (isYou) ...[
            const SizedBox(height: 16),
            _Note(text: l10n.adminAdminsCurrentAdminHint),
          ],
        ],
      );
    }
    return _detailFrame(context, _adminDetailsKey, body);
  }

  List<Widget> _buildRolesTab(
    BuildContext context,
    AppLocalizations l10n,
    bool wide,
  ) {
    if (_loadingRoles) {
      return const [AdminLoadingState()];
    }
    if (_rolesError != null) {
      return [AdminErrorState(message: _rolesError!, onRetry: _loadRoles)];
    }
    if (_roles.isEmpty) {
      return [
        AdminEmptyState(
          message: l10n.adminAdminsNoRoleSelection,
          icon: Icons.security_outlined,
        ),
      ];
    }
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, role) in _roles.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _RoleRow(
            role: role,
            description: _roleDescription(role, l10n),
            selected: _selectedRole?.id == role.id,
            onTap: () => _openRole(role.id),
          ),
        ],
      ],
    );
    final detail = _buildRoleDetail(context, l10n);
    if (!wide) return [list, const SizedBox(height: 16), detail];
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: list),
          const SizedBox(width: 16),
          Expanded(flex: 6, child: detail),
        ],
      ),
    ];
  }

  Widget _buildRoleDetail(BuildContext context, AppLocalizations l10n) {
    final role = _selectedRole;
    final permissionsPayload = _permissionsPayload;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Widget body;
    if (role == null || permissionsPayload == null) {
      body = AdminEmptyState(
        message: l10n.adminAdminsNoRoleSelection,
        icon: Icons.security_outlined,
      );
    } else if (_roleDetailLoading) {
      body = const AdminLoadingState(padding: EdgeInsets.all(24));
    } else if (_roleDetailError != null) {
      body = AdminErrorState(
        message: _roleDetailError!,
        onRetry: () => _selectRole(role.id),
      );
    } else {
      final description = _roleDescription(role, l10n);
      final changed = !setEquals(_draftPermissionIds, _permissionIdsOf(role));
      final groups = _groupByArea(
        permissionsPayload.items,
        (permission) => permission.name,
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adminRoleLabel(role.name, l10n),
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      l10n.adminRoleStats(
                          role.permissionCount, role.adminCount),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: l10n.adminAdminsEditRoleAction,
                onPressed: () => _showEditRoleDialog(role),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _SectionTitle(title: l10n.adminAdminsPermissionsSection),
              ),
              Text(
                l10n.adminAdminsPermissionsPicked(
                  _draftPermissionIds.length,
                  permissionsPayload.items.length,
                ),
                style: theme.textTheme.labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (area, permissions) in groups) ...[
            Text(
              _areaLabel(area, l10n),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final permission in permissions)
                  FilterChip(
                    label: Text(_actionLabel(permission.name, l10n)),
                    tooltip: permission.description.isEmpty
                        ? null
                        : permission.description,
                    selected: _draftPermissionIds.contains(permission.id),
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _draftPermissionIds.add(permission.id);
                        } else {
                          _draftPermissionIds.remove(permission.id);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: changed
                  ? () => _saveRolePermissions(role, {..._draftPermissionIds})
                  : null,
              style: _naturalSize,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(l10n.adminAdminsSavePermissionsAction),
            ),
          ),
        ],
      );
    }
    return _detailFrame(context, _roleDetailsKey, body);
  }
}

// --- Permission names -------------------------------------------------------
//
// The API sends "admin.<area>.<action>" keys. They read as an area heading
// ("Content") with short actions under it ("View", "Publish").

const _areaOrder = [
  'content',
  'users',
  'children',
  'support',
  'subscription',
  'reports',
  'analytics',
  'audit',
  'diagnostics',
  'settings',
  'admins',
];

const _actionOrder = [
  'view',
  'create',
  'edit',
  'publish',
  'reply',
  'close',
  'ban',
  'override',
  'manage',
  'delete',
];

(String, String)? _permissionParts(String name) {
  final parts = name.split('.');
  if (parts.length != 3 || parts.first != 'admin') return null;
  return (parts[1], parts[2]);
}

int _rank(List<String> order, String key) {
  final index = order.indexOf(key);
  return index < 0 ? order.length : index;
}

String _areaLabel(String area, AppLocalizations l10n) =>
    l10n.adminPermissionArea(area) ?? area;

/// "admin.content.publish" → "Publish". Names that don't follow the
/// pattern come back whole so nothing is hidden.
String _actionLabel(String name, AppLocalizations l10n) {
  final parts = _permissionParts(name);
  if (parts == null) return name;
  return l10n.adminPermissionAction(parts.$2) ?? parts.$2;
}

/// Groups permissions by area, areas and actions in a steady order.
List<(String, List<T>)> _groupByArea<T>(
  Iterable<T> items,
  String Function(T) nameOf,
) {
  final groups = <String, List<T>>{};
  for (final item in items) {
    final area = _permissionParts(nameOf(item))?.$1 ?? 'other';
    groups.putIfAbsent(area, () => []).add(item);
  }
  for (final list in groups.values) {
    list.sort((a, b) {
      final actionA = _permissionParts(nameOf(a))?.$2 ?? nameOf(a);
      final actionB = _permissionParts(nameOf(b))?.$2 ?? nameOf(b);
      return _rank(_actionOrder, actionA)
          .compareTo(_rank(_actionOrder, actionB));
    });
  }
  final areas = groups.keys.toList()
    ..sort((a, b) => _rank(_areaOrder, a).compareTo(_rank(_areaOrder, b)));
  return [for (final area in areas) (area, groups[area]!)];
}

// --- Pieces -----------------------------------------------------------------

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.email, this.radius = 20});

  final String name;
  final String email;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final source = name.trim().isNotEmpty ? name.trim() : email;
    final initial = source.isEmpty ? '?' : source.characters.first;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}

class _YouPill extends StatelessWidget {
  const _YouPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tone = Theme.of(context).colorScheme.tertiary;
    return AdminUserPill(
      icon: Icons.person_rounded,
      label: label,
      foreground: tone,
      background: tone.withValuesCompat(alpha: 0.12),
    );
  }
}

class _RolePill extends StatelessWidget {
  const _RolePill({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = Theme.of(context).colorScheme.primary;
    return AdminUserPill(
      icon: Icons.shield_outlined,
      label: adminRoleLabel(role, l10n),
      foreground: tone,
      background: tone.withValuesCompat(alpha: 0.1),
    );
  }
}

/// A tappable list card with the selected look the other admin lists use.
class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValuesCompat(alpha: 0.45)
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
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ),
    );
  }
}

class _AdminRow extends StatelessWidget {
  const _AdminRow({
    required this.admin,
    required this.isYou,
    required this.selected,
    required this.onTap,
  });

  final AdminUser admin;
  final bool isYou;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final hasName = admin.name.trim().isNotEmpty;
    return _SelectableCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(name: admin.name, email: admin.email),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasName ? admin.name : admin.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (hasName)
                  Text(
                    admin.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final role in admin.roles) _RolePill(role: role),
                    if (admin.roles.isEmpty)
                      Text(
                        l10n.adminAdminsNoRoles,
                        style:
                            theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    // Active is the norm; only call out the exception.
                    if (!admin.isActive)
                      const AdminUserStatusPill(isActive: false),
                    if (isYou) _YouPill(label: l10n.adminAdminsYou),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({
    required this.role,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final AdminRoleRecord role;
  final String? description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    return _SelectableCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primary.withValuesCompat(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.shield_outlined, color: scheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adminRoleLabel(role.name, l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (description != null)
                  Text(
                    description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                const SizedBox(height: 6),
                Text(
                  l10n.adminRoleStats(role.permissionCount, role.adminCount),
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What an admin may do, by area. Everything reads as one line.
class _PermissionSummary extends StatelessWidget {
  const _PermissionSummary({required this.names, required this.all});

  final List<String> names;
  final List<AdminPermissionRecord>? all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (names.isEmpty) {
      return Text(
        l10n.adminAdminsNoPermissions,
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    final every = all;
    if (every != null &&
        every.isNotEmpty &&
        every.every((permission) => names.contains(permission.name))) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: AdminUserPill(
          icon: Icons.verified_user_rounded,
          label: l10n.adminAdminsAllPermissions,
          foreground: scheme.primary,
          background: scheme.primary.withValuesCompat(alpha: 0.1),
        ),
      );
    }
    final separator =
        Directionality.of(context) == TextDirection.rtl ? '، ' : ', ';
    return _InfoGrid(entries: [
      for (final (area, list) in _groupByArea(names, (name) => name))
        (
          _areaLabel(area, l10n),
          list.map((name) => _actionLabel(name, l10n)).join(separator),
        ),
    ]);
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValuesCompat(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded,
              size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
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
      final columns = constraints.maxWidth >= 300 ? 2 : 1;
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
