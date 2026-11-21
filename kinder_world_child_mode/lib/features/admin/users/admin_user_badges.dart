import 'package:flutter/material.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_parent_user.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';

/// Small pills and the initial avatar shared by the users list and the
/// user details page. Colours come from the theme so they hold up in dark.

class AdminUserAvatar extends StatelessWidget {
  const AdminUserAvatar({super.key, required this.user, this.radius = 18});

  final AdminParentUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final source = user.name.trim().isNotEmpty ? user.name.trim() : user.email;
    final initial = source.isEmpty ? '?' : source.characters.first;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}

class AdminUserPill extends StatelessWidget {
  const AdminUserPill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminUserStatusPill extends StatelessWidget {
  const AdminUserStatusPill({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final tone = isActive ? colorScheme.primary : colorScheme.error;
    return AdminUserPill(
      icon: isActive ? Icons.check_circle_rounded : Icons.block_rounded,
      label: isActive
          ? l10n.adminUsersStatusActive
          : l10n.adminUsersStatusDisabled,
      foreground: tone,
      background: tone.withValuesCompat(alpha: 0.12),
    );
  }
}

class AdminUserPlanPill extends StatelessWidget {
  const AdminUserPlanPill({super.key, required this.plan});

  final String plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final (Color fg, IconData icon) = switch (plan.trim().toUpperCase()) {
      'PREMIUM' => (
          dark ? const Color(0xFFFFC24D) : const Color(0xFF8A5A00),
          Icons.workspace_premium_rounded,
        ),
      'FAMILY_PLUS' => (
          dark ? const Color(0xFF66D9E8) : const Color(0xFF0B7285),
          Icons.diversity_3_rounded,
        ),
      _ => (colorScheme.onSurfaceVariant, Icons.card_membership_rounded),
    };
    return AdminUserPill(
      icon: icon,
      label: adminPlanLabel(plan, l10n),
      foreground: fg,
      background: fg.withValuesCompat(alpha: dark ? 0.16 : 0.12),
    );
  }
}
