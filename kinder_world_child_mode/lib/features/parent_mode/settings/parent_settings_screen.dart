import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/api/api_providers.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/providers/auth_controller.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/plan_provider.dart';
import 'package:kinder_world/core/subscription/plan_info.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/widgets/parent_design_system.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

class ParentSettingsScreen extends ConsumerWidget {
  const ParentSettingsScreen({super.key});

  void _safeNavigate(VoidCallback action) {
    Future.microtask(action);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final parent = context.parentTheme;
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final currentPlan = ref.watch(planInfoProvider).asData?.value ??
        PlanInfo.fromTier(PlanTier.free);
    final bool isPremium = currentPlan.tier != PlanTier.free;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: colors.onSurface),
          onPressed: () => context.appBack(fallback: Routes.parentDashboard),
        ),
        title: Text(
          l10n.settings,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
            letterSpacing: -0.3,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
              height: 1,
              color: colors.outlineVariant.withValuesCompat(alpha: 0.4)),
        ),
      ),
      body: SafeArea(
        child: ListView(
          // Cap the reading width at 720 on wide screens by growing the side
          // padding, so the scrollbar stays at the window edge.
          padding: EdgeInsets.symmetric(
            horizontal: math.max(
              16.0,
              (MediaQuery.sizeOf(context).width -
                      AppBreakpoints.contentMaxWidth) /
                  2,
            ),
            vertical: 20,
          ),
          children: [
            // â”€â”€ Profile Header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            _ProfileHeader(
              name: user?.name ?? l10n.parentFallback,
              email: user?.email ?? '',
              isPremium: isPremium,
              onEditTap: () =>
                  _safeNavigate(() => context.push(Routes.parentProfile)),
            ),
            const SizedBox(height: 24),

            // â”€â”€ Account â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            ParentSettingsGroup(
              label: l10n.accountSection,
              tiles: [
                ParentSettingsTile(
                  icon: Icons.lock_rounded,
                  iconColor: colors.tertiary,
                  title: l10n.changePassword,
                  subtitle: l10n.changePasswordSubtitle,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentChangePassword)),
                ),
                ParentSettingsTile(
                  icon: Icons.pin_rounded,
                  iconColor: parent.info,
                  title: l10n.manageParentPin,
                  subtitle: l10n.manageParentPinSubtitle,
                  onTap: () => _safeNavigate(
                    () => context.push(
                      '${Routes.parentPin}?mode=change&redirect=${Uri.encodeComponent(Routes.parentSettings)}',
                    ),
                  ),
                ),
                ParentSettingsTile(
                  icon: Icons.notifications_rounded,
                  iconColor: parent.warning,
                  title: l10n.notifications,
                  subtitle: l10n.notificationsSubtitle,
                  showDivider: false,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentNotifications)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // â”€â”€ Family â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            ParentSettingsGroup(
              label: l10n.familySection,
              tiles: [
                ParentSettingsTile(
                  icon: Icons.shield_outlined,
                  iconColor: parent.info,
                  title: l10n.safetyDashboard,
                  subtitle: l10n.safetyDashboardSubtitle,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentSafetyDashboard)),
                ),
                ParentSettingsTile(
                  icon: Icons.child_care_rounded,
                  iconColor: parent.success,
                  title: l10n.childProfiles,
                  subtitle: l10n.childProfilesSubtitle,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentChildManagement)),
                ),
                ParentSettingsTile(
                  icon: Icons.security_rounded,
                  iconColor: parent.danger,
                  title: l10n.parentalControls,
                  subtitle: l10n.parentalControlsSubtitle,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentControls)),
                ),
                ParentSettingsTile(
                  icon: Icons.workspace_premium_rounded,
                  iconColor: parent.reward,
                  title: l10n.subscription,
                  subtitle: isPremium ? l10n.premiumActive : l10n.upgradePlan,
                  trailing: isPremium
                      ? const ParentStatusBadge(
                          status: ParentBadgeStatus.premium)
                      : null,
                  showDivider: false,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentSubscription)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // â”€â”€ Preferences â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            ParentSettingsGroup(
              label: l10n.preferencesSection,
              tiles: [
                ParentSettingsTile(
                  icon: Icons.language_rounded,
                  iconColor: parent.info,
                  title: l10n.language,
                  subtitle: l10n.languageSubtitle,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentLanguage)),
                ),
                ParentSettingsTile(
                  icon: Icons.palette_rounded,
                  iconColor: colors.tertiary,
                  title: l10n.theme,
                  subtitle: l10n.themeSubtitle,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentTheme)),
                ),
                ParentSettingsTile(
                  icon: Icons.accessibility_new_rounded,
                  iconColor: parent.info,
                  title: l10n.accessibilitySettings,
                  subtitle: l10n.accessibilitySettingsSubtitle,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentAccessibility)),
                ),
                ParentSettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  iconColor: parent.primary,
                  title: l10n.privacySettings,
                  subtitle: l10n.privacySettingsSubtitle,
                  showDivider: false,
                  onTap: () => _safeNavigate(
                      () => context.push(Routes.parentPrivacySettings)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // â”€â”€ Support â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            ParentSettingsGroup(
              label: l10n.supportSection,
              tiles: [
                ParentSettingsTile(
                  icon: Icons.help_rounded,
                  iconColor: parent.info,
                  title: l10n.helpFaq,
                  subtitle: l10n.helpFaqSubtitle,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentHelp)),
                ),
                ParentSettingsTile(
                  icon: Icons.mail_rounded,
                  iconColor: parent.success,
                  title: l10n.contactUs,
                  subtitle: l10n.contactUsSubtitle,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentContactUs)),
                ),
                ParentSettingsTile(
                  icon: Icons.info_rounded,
                  iconColor: colors.secondary,
                  title: l10n.about,
                  subtitle: l10n.aboutSubtitle,
                  showDivider: false,
                  onTap: () =>
                      _safeNavigate(() => context.push(Routes.parentAbout)),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // â”€â”€ Danger Zone â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            ParentSettingsGroup(
              tiles: [
                ParentSettingsTile(
                  icon: Icons.logout_rounded,
                  title: l10n.logout,
                  isDestructive: true,
                  trailing: const SizedBox.shrink(),
                  onTap: () async {
                    final confirmed = await _confirmLogout(context, l10n);
                    if (confirmed && context.mounted) {
                      await ref
                          .read(childSessionControllerProvider.notifier)
                          .endChildSession();
                      await ref.read(authControllerProvider.notifier).logout();
                      if (context.mounted) {
                        context.go(Routes.selectUserType);
                      }
                    }
                  },
                ),
                // Basic version; the design branch will restyle it.
                ParentSettingsTile(
                  icon: Icons.delete_forever_rounded,
                  title: l10n.deleteAccount,
                  subtitle: l10n.deleteAccountSubtitle,
                  isDestructive: true,
                  showDivider: false,
                  trailing: const SizedBox.shrink(),
                  onTap: () => _deleteAccount(context, ref, l10n),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // â”€â”€ App version footnote â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Center(
              child: Text(
                l10n.appVersionLabel('1.0.0'),
                // Full muted colour: at half strength it was too faint to read.
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccount(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final credentials = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _DeleteAccountDialog(l10n: l10n),
    );
    if (credentials == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authApiProvider).deleteAccount(
            password: credentials.$1,
            twoFactorCode: credentials.$2,
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountFailed)));
      return;
    }
    await ref.read(childSessionControllerProvider.notifier).endChildSession();
    await ref.read(authControllerProvider.notifier).logout();
    if (context.mounted) {
      context.go(Routes.selectUserType);
    }
  }

  Future<bool> _confirmLogout(
      BuildContext context, AppLocalizations l10n) async {
    final parent = context.parentTheme;
    final textTheme = Theme.of(context).textTheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.logoutTitle,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        content: Text(l10n.logoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: parent.danger,
              foregroundColor: parent.danger.onColor,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Asks for the current password (and optional 2FA code) before deletion.
/// Returns (password, twoFactorCode) or null when cancelled.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final parent = context.parentTheme;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n.deleteAccount),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteAccountMessage),
            const SizedBox(height: 16),
            TextField(
              key: const Key('delete_account_password'),
              controller: _password,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              decoration:
                  InputDecoration(labelText: l10n.deleteAccountPasswordLabel),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('delete_account_2fa'),
              controller: _code,
              keyboardType: TextInputType.number,
              decoration:
                  InputDecoration(labelText: l10n.deleteAccountTwoFactorLabel),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('delete_account_confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: parent.danger,
            foregroundColor: parent.danger.onColor,
          ),
          onPressed: _password.text.isEmpty
              ? null
              : () => Navigator.of(context).pop((_password.text, _code.text)),
          child: Text(l10n.deleteAccount),
        ),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// PROFILE HEADER
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final bool isPremium;
  final VoidCallback? onEditTap;

  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.isPremium,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final parent = context.parentTheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValuesCompat(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar circle
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  parent.primary,
                  parent.success,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'P',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: parent.primary.onColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Name + email
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    email,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                if (isPremium)
                  const ParentStatusBadge(status: ParentBadgeStatus.premium)
                else
                  const ParentStatusBadge(status: ParentBadgeStatus.active),
              ],
            ),
          ),
          // Edit button: a real button, so it has a hover/press state, a
          // tooltip and a name for screen readers.
          IconButton.filledTonal(
            onPressed: onEditTap,
            tooltip: AppLocalizations.of(context)!.editProfile,
            icon: const Icon(Icons.edit_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
