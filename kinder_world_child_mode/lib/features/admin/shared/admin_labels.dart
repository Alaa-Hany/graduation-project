import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;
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

/// "PREMIUM" → "مميز". Unknown plans keep their key.
String adminPlanLabel(String plan, AppLocalizations l10n) {
  switch (plan.trim().toUpperCase()) {
    case 'FREE':
      return l10n.adminPlanFree;
    case 'PREMIUM':
      return l10n.adminPlanPremium;
    case 'FAMILY_PLUS':
      return l10n.adminPlanFamilyPlus;
    default:
      return plan;
  }
}

/// An API timestamp in the app language ("17 نوفمبر، 9:30 ص"), not ISO.
/// Text that doesn't parse comes back as it was.
String adminDateLabel(BuildContext context, String raw,
    {bool withTime = true}) {
  final date = DateTime.tryParse(raw)?.toLocal();
  if (date == null) return raw;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final day = withTime ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale);
  return withTime ? day.add_jm().format(date) : day.format(date);
}
