import 'package:kinder_world/core/localization/app_localizations.dart';

/// Readable names for values the admin API sends as raw keys.

/// "super_admin" → "المسؤول العام". Unknown roles keep their key.
String adminRoleLabel(String role, AppLocalizations l10n) {
  switch (role) {
    case 'super_admin':
      return l10n.adminRoleSuperAdmin;
    case 'content_admin':
      return l10n.adminRoleContentAdmin;
    case 'support_admin':
      return l10n.adminRoleSupportAdmin;
    case 'analytics_admin':
      return l10n.adminRoleAnalyticsAdmin;
    case 'finance_admin':
      return l10n.adminRoleFinanceAdmin;
    default:
      return role;
  }
}
