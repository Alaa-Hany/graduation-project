import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/privacy_settings.dart';
import 'package:kinder_world/core/providers/privacy_provider.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/parent_design_system.dart';

class ParentPrivacySettingsScreen extends ConsumerStatefulWidget {
  const ParentPrivacySettingsScreen({super.key});

  @override
  ConsumerState<ParentPrivacySettingsScreen> createState() =>
      _ParentPrivacySettingsScreenState();
}

class _ParentPrivacySettingsScreenState
    extends ConsumerState<ParentPrivacySettingsScreen> {
  PrivacySettings? _localSettings;
  bool _saving = false;

  Future<void> _updateSettings(PrivacySettings next) async {
    if (_saving) return;
    final previous = _localSettings;
    setState(() {
      _saving = true;
      _localSettings = next;
    });

    final success =
        await ref.read(privacyControllerProvider.notifier).updateSettings(next);
    if (!mounted) return;
    if (!success) {
      setState(() {
        _localSettings = previous;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.error)),
      );
    } else {
      ref.invalidate(privacyProvider);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final privacyState = ref.watch(privacyProvider);
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final side = parentSidePadding(context);
    Widget toggle({
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      return SwitchListTile(
        secondary: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.primary.withValuesCompat(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: colors.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        value: value,
        onChanged: _saving ? null : onChanged,
      );
    }

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: parentSubPageAppBar(context, title: l10n.parentPrivacySettings),
      body: privacyState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ParentEmptyState(
          icon: Icons.cloud_off_rounded,
          title: l10n.privacySettingsError,
          subtitle: l10n.pleaseTryAgain,
          action: FilledButton.icon(
            onPressed: () => ref.invalidate(privacyProvider),
            // The theme makes filled buttons full-width; a retry under a
            // centred message reads better at its own size.
            style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retryAction),
          ),
        ),
        data: (privacySettings) {
          final current = _localSettings ?? privacySettings;
          _localSettings ??= privacySettings;
          // The three switches sit in one card with icons; the note under
          // them is a light tinted card instead of a boxed primary border.
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 20, side, 24),
            children: [
              ParentCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    toggle(
                      icon: Icons.insights_rounded,
                      title: l10n.analyticsTitle,
                      subtitle: l10n.analyticsSubtitle,
                      value: current.analyticsEnabled,
                      onChanged: (value) => _updateSettings(
                        current.copyWith(analyticsEnabled: value),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    toggle(
                      icon: Icons.auto_awesome_rounded,
                      title: l10n.personalizedRecommendationsTitle,
                      subtitle: l10n.personalizedRecommendationsSubtitle,
                      value: current.personalizedRecommendations,
                      onChanged: (value) => _updateSettings(
                        current.copyWith(personalizedRecommendations: value),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    toggle(
                      icon: Icons.block_rounded,
                      title: l10n.dataCollectionOptOutTitle,
                      subtitle: l10n.dataCollectionOptOutSubtitle,
                      value: current.dataCollectionOptOut,
                      onChanged: (value) => _updateSettings(
                        current.copyWith(dataCollectionOptOut: value),
                      ),
                    ),
                  ],
                ),
              ),
              if (_saving) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(minHeight: 2),
              ],
              const SizedBox(height: 20),
              ParentCard(
                // Blended onto the surface so the card's shadow doesn't show
                // through a see-through tint and turn it grey.
                backgroundColor: Color.alphaBlend(
                  colors.primary.withValuesCompat(alpha: 0.06),
                  colors.surface,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, color: colors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.privacyInfoTitle,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.privacyInfoBody,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              height: 1.5,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
