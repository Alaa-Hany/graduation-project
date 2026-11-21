import 'package:flutter/material.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_child_record.dart';

/// Pieces shared by the children list and the child details page.

/// The child's first letter on a soft circle.
class AdminChildAvatar extends StatelessWidget {
  const AdminChildAvatar({super.key, required this.name, this.radius = 18});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final trimmed = name.trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.secondaryContainer,
      child: trimmed.isEmpty
          ? Icon(
              Icons.face_rounded,
              size: radius,
              color: colorScheme.onSecondaryContainer,
            )
          : Text(
              trimmed.characters.first.toUpperCase(),
              style: TextStyle(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.bold,
                fontSize: radius * 0.75,
              ),
            ),
    );
  }
}

/// Who the parent is, as well as the record tells: name, then e-mail,
/// then "Parent #id".
String adminChildParentLabel(AdminChildRecord child, AppLocalizations l10n) {
  final name = (child.parent?['name'] as String?)?.trim() ?? '';
  if (name.isNotEmpty) return name;
  final email = (child.parent?['email'] as String?)?.trim() ?? '';
  if (email.isNotEmpty) return email;
  return '${l10n.adminChildrenParentColumn} #${child.parentId}';
}

/// The parent's e-mail when the label above shows their name, else null.
String? adminChildParentEmail(AdminChildRecord child) {
  final name = (child.parent?['name'] as String?)?.trim() ?? '';
  final email = (child.parent?['email'] as String?)?.trim() ?? '';
  return name.isNotEmpty && email.isNotEmpty ? email : null;
}
