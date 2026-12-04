import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_management_activity.dart';
import 'package:kinder_world/core/models/admin_parent_user.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_form_dialog.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';
import 'package:kinder_world/features/admin/users/admin_user_badges.dart';

/// IMPORTANT:
/// All UI text must use AppLocalizations.
/// Hardcoded strings are NOT allowed.

class AdminUserDetailsScreen extends ConsumerStatefulWidget {
  const AdminUserDetailsScreen({
    super.key,
    required this.userId,
  });

  final int userId;

  @override
  ConsumerState<AdminUserDetailsScreen> createState() =>
      _AdminUserDetailsScreenState();
}

class _AdminUserDetailsScreenState
    extends ConsumerState<AdminUserDetailsScreen> {
  AdminParentUser? _user;
  AdminUserActivityDetails? _activity;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AdminUserDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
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
        repo.fetchUserDetail(widget.userId),
        repo.fetchUserActivity(widget.userId),
      ]);
      if (!mounted) return;
      setState(() {
        _user = results[0] as AdminParentUser;
        _activity = results[1] as AdminUserActivityDetails;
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

  Future<void> _resetPassword() async {
    final l10n = AppLocalizations.of(context)!;
    final user = _user;
    if (user == null) return;
    final passwordController = TextEditingController();

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AdminFormDialog(
            title: l10n.adminUsersResetPasswordTitle,
            submitLabel: l10n.adminUsersResetPasswordAction,
            onSubmit: () => Navigator.of(context).pop(true),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.adminUsersResetPasswordHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.adminUsersPasswordField,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ) ??
        false;

    if (!confirmed || !mounted) return;

    final temporaryPassword =
        await ref.read(adminManagementRepositoryProvider).resetUserPassword(
              user.id,
              newPassword: passwordController.text.trim(),
            );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.adminUsersResetPasswordSuccess(temporaryPassword),
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    final canEdit = admin?.hasPermission('admin.users.edit') ?? false;
    if (!(admin?.hasPermission('admin.users.view') ?? false)) {
      return const AdminPermissionPlaceholder();
    }
    if (_loading) {
      return const AdminLoadingState(padding: EdgeInsets.all(24));
    }
    if (_error != null || _user == null) {
      return AdminErrorState(
        message: _error ?? l10n.unexpectedError,
        onRetry: _load,
      );
    }

    final user = _user!;
    final activity = _activity;
    final summary = activity?.summary;
    final notifications =
        activity?.notifications ?? const <AdminUserNotificationPreview>[];
    final tickets =
        activity?.supportTickets ?? const <AdminUserSupportTicketPreview>[];
    final lastUpdated = summary?.lastUpdatedAt ?? user.updatedAt;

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
                  _ProfileCard(
                    user: user,
                    onResetPassword: canEdit ? _resetPassword : null,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatTile(
                        width: statWidth,
                        icon: Icons.child_care_rounded,
                        label: l10n.adminUsersChildrenColumn,
                        value: '${summary?.childCount ?? user.childCount}',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.notifications_none_rounded,
                        label: l10n.adminUsersNotificationsMetric,
                        value: '${summary?.notificationCount ?? 0}',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.support_agent_rounded,
                        label: l10n.adminUsersSupportMetric,
                        value: '${summary?.supportTicketCount ?? 0}',
                      ),
                      _StatTile(
                        width: statWidth,
                        icon: Icons.update_rounded,
                        label: l10n.adminUsersLastUpdatedMetric,
                        value: lastUpdated == null
                            ? l10n.notAvailable
                            : adminDateLabel(context, lastUpdated),
                        small: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    icon: Icons.child_care_rounded,
                    title: l10n.adminUsersChildrenSection,
                    child: user.children.isEmpty
                        ? _EmptyLine(l10n.adminUsersNoChildren)
                        : Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final child in user.children)
                                _ChildChip(
                                  name: (child['name'] as String?)
                                              ?.trim()
                                              .isNotEmpty ==
                                          true
                                      ? child['name'] as String
                                      : l10n.notAvailable,
                                  id: '${child['id']}',
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _SectionCard(
                        width: halfWidth,
                        icon: Icons.notifications_none_rounded,
                        title: l10n.adminUsersNotificationsSection,
                        child: notifications.isEmpty
                            ? _EmptyLine(l10n.noNotifications)
                            : Column(
                                children: [
                                  for (final entry in notifications)
                                    _FeedRow(
                                      title: entry.title.isEmpty
                                          ? l10n.notAvailable
                                          : entry.title,
                                      date: entry.createdAt,
                                      highlighted: !entry.isRead,
                                    ),
                                ],
                              ),
                      ),
                      _SectionCard(
                        width: halfWidth,
                        icon: Icons.support_agent_rounded,
                        title: l10n.adminUsersSupportSection,
                        child: tickets.isEmpty
                            ? _EmptyLine(l10n.adminSupportNoTickets)
                            : Column(
                                children: [
                                  for (final entry in tickets)
                                    _FeedRow(
                                      title: entry.subject.isEmpty
                                          ? l10n.notAvailable
                                          : entry.subject,
                                      date: entry.createdAt,
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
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

/// Who this is at a glance: avatar, name, address, status, plan and
/// join date, with the one account action beside them.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, this.onResetPassword});

  final AdminParentUser user;
  final VoidCallback? onResetPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final hasName = user.name.trim().isNotEmpty;
    final joined = user.createdAt;

    final identity = Row(
      children: [
        AdminUserAvatar(user: user, radius: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasName ? user.name : user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (hasName)
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  textAlign: rtl ? TextAlign.right : TextAlign.left,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    // Under the name row, so the pills get the card's full width on a phone.
    final pills = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        AdminUserStatusPill(isActive: user.isActive),
        AdminUserPlanPill(plan: user.plan),
        if (joined != null)
          AdminUserPill(
            icon: Icons.event_rounded,
            label: l10n.adminUsersJoined(
              adminDateLabel(context, joined, withTime: false),
            ),
            foreground: colorScheme.onSurfaceVariant,
            background: colorScheme.surfaceContainerHighest,
          ),
      ],
    );

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [identity, const SizedBox(height: 14), pills],
    );

    final reset = onResetPassword == null
        ? null
        : OutlinedButton.icon(
            onPressed: onResetPassword,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.lock_reset_rounded, size: 18),
            label: Text(l10n.adminUsersResetPasswordTitle),
          );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (reset == null) return summary;
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [summary, const SizedBox(height: 14), reset],
              );
            }
            return Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: 12),
                reset,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    this.small = false,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final bool small;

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
                style: (small
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.titleLarge)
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

class _ChildChip extends StatelessWidget {
  const _ChildChip({required this.name, required this.id});

  final String name;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 14, 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValuesCompat(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.secondaryContainer,
            child: Icon(
              Icons.face_rounded,
              size: 18,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${l10n.labelId} $id',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValuesCompat(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line of a recent-activity list: a dot, the title and when.
class _FeedRow extends StatelessWidget {
  const _FeedRow({
    required this.title,
    required this.date,
    this.highlighted = false,
  });

  final String title;
  final String? date;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsetsDirectional.only(top: 7, end: 10),
            decoration: BoxDecoration(
              color: highlighted
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValuesCompat(alpha: 0.25),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: highlighted ? FontWeight.w700 : null,
                  ),
                ),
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
