import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/admin_subscription_models.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/material_compat.dart';
import 'package:kinder_world/features/admin/auth/admin_auth_provider.dart';
import 'package:kinder_world/features/admin/management/admin_management_repository.dart';
import 'package:kinder_world/features/admin/shared/admin_labels.dart';
import 'package:kinder_world/features/admin/shared/admin_permission_placeholder.dart';
import 'package:kinder_world/features/admin/shared/admin_state_widgets.dart';

class AdminSystemSettingsScreen extends ConsumerStatefulWidget {
  const AdminSystemSettingsScreen({super.key});

  @override
  ConsumerState<AdminSystemSettingsScreen> createState() =>
      _AdminSystemSettingsScreenState();
}

class _AdminSystemSettingsScreenState
    extends ConsumerState<AdminSystemSettingsScreen> {
  static const _plans = ['FREE', 'PREMIUM', 'FAMILY_PLUS'];

  bool _loading = true;
  bool _saving = false;
  String? _error;
  AdminSystemSettingsPayload? _payload;

  String _defaultPlan = 'FREE';
  final TextEditingController _childLimitController = TextEditingController();

  // Buttons take the theme's full width; let them keep their own size.
  static final _naturalSize =
      ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(0, 44)));

  @override
  void initState() {
    super.initState();
    _childLimitController.addListener(_onDefaultsEdited);
    _load();
  }

  @override
  void dispose() {
    _childLimitController.dispose();
    super.dispose();
  }

  void _onDefaultsEdited() {
    if (mounted) setState(() {});
  }

  Map<String, dynamic> _savedDefaults() {
    final effective = _payload?.effective ?? const {};
    return effective['defaults'] is Map
        ? Map<String, dynamic>.from(effective['defaults'] as Map)
        : <String, dynamic>{};
  }

  String _savedPlan() =>
      (_savedDefaults()['default_plan']?.toString() ?? 'FREE').toUpperCase();

  int _savedChildLimit() =>
      int.tryParse(_savedDefaults()['default_child_limit']?.toString() ?? '') ??
      1;

  int get _childLimit => int.tryParse(_childLimitController.text.trim()) ?? 1;

  bool get _defaultsChanged =>
      _defaultPlan != _savedPlan() || _childLimit != _savedChildLimit();

  void _syncDefaultControllers(AdminSystemSettingsPayload payload) {
    _payload = payload;
    _defaultPlan = _savedPlan();
    _childLimitController.text = '${_savedChildLimit()}';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final payload = await ref
          .read(adminManagementRepositoryProvider)
          .fetchAdminSettings();
      if (!mounted) return;
      setState(() {
        _syncDefaultControllers(payload);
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

  Future<void> _save(Map<String, dynamic> updates) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      final payload = await ref
          .read(adminManagementRepositoryProvider)
          .updateAdminSettings(updates);
      if (!mounted) return;
      setState(() {
        _syncDefaultControllers(payload);
        _saving = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminSettingsSaved)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminSettingsSaveFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  /// The newest change across all settings, if the API says when.
  String? _lastChange(AdminSystemSettingsPayload payload) {
    DateTime? newest;
    String? raw;
    for (final entry in payload.settings.values) {
      final at = entry.updatedAt;
      final parsed = at == null ? null : DateTime.tryParse(at);
      if (parsed != null && (newest == null || parsed.isAfter(newest))) {
        newest = parsed;
        raw = at;
      }
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.watch(currentAdminProvider);
    if (!(admin?.hasPermission('admin.settings.edit') ?? false)) {
      return const AdminPermissionPlaceholder();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final wide = constraints.maxWidth >= 900;
        final payload = _payload;
        return SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminPageHeader(
                    title: l10n.adminSystemSettingsTitle,
                    subtitle: l10n.adminSystemSettingsSubtitle,
                    actions: [
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _load,
                        style: _naturalSize,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.adminRefreshTooltip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_loading)
                    const AdminLoadingState()
                  else if (_error != null)
                    AdminErrorState(message: _error!, onRetry: _load)
                  else if (payload == null)
                    AdminEmptyState(message: l10n.noSettingsFound)
                  else
                    ..._buildSettings(context, l10n, payload, wide),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSettings(
    BuildContext context,
    AppLocalizations l10n,
    AdminSystemSettingsPayload payload,
    bool wide,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final effective = payload.effective;
    final maintenance = effective['maintenance_mode'] as bool? ?? false;
    final featureFlags = effective['feature_flags'] is Map
        ? Map<String, dynamic>.from(effective['feature_flags'] as Map)
        : <String, dynamic>{};
    final lastChange = _lastChange(payload);

    final access = _Section(
      icon: Icons.tune_rounded,
      title: l10n.adminSettingsAccessTitle,
      children: [
        _SwitchRow(
          icon: Icons.build_rounded,
          tone: cs.error,
          title: l10n.adminSettingsMaintenanceMode,
          hint: l10n.adminSettingsMaintenanceModeHint,
          value: maintenance,
          onChanged:
              _saving ? null : (value) => _save({'maintenance_mode': value}),
        ),
        _SwitchRow(
          icon: Icons.how_to_reg_rounded,
          tone: cs.primary,
          title: l10n.adminSettingsRegistrationEnabled,
          hint: l10n.adminSettingsRegistrationEnabledHint,
          value: effective['registration_enabled'] as bool? ?? true,
          onChanged: _saving
              ? null
              : (value) => _save({'registration_enabled': value}),
        ),
        _SwitchRow(
          icon: Icons.smart_toy_outlined,
          tone: cs.tertiary,
          title: l10n.adminSettingsAiBuddyEnabled,
          hint: l10n.adminSettingsAiBuddyEnabledHint,
          value: effective['ai_buddy_enabled'] as bool? ?? true,
          onChanged:
              _saving ? null : (value) => _save({'ai_buddy_enabled': value}),
        ),
      ],
    );

    final flags = featureFlags.isEmpty
        ? null
        : _Section(
            icon: Icons.flag_outlined,
            title: l10n.adminSettingsFeatureFlagsTitle,
            children: [
              for (final entry in featureFlags.entries)
                _SwitchRow(
                  icon: _flagIcon(entry.key),
                  tone: cs.secondary,
                  title: l10n.adminSettingsFlagName(entry.key) ?? entry.key,
                  value: entry.value as bool? ?? false,
                  onChanged: _saving
                      ? null
                      : (value) {
                          final updated =
                              Map<String, dynamic>.from(featureFlags)
                                ..[entry.key] = value;
                          _save({'feature_flags': updated});
                        },
                ),
            ],
          );

    final plans = [
      ..._plans,
      if (!_plans.contains(_defaultPlan)) _defaultPlan,
    ];
    final fieldDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
    final defaults = _Section(
      icon: Icons.settings_suggest_outlined,
      title: l10n.adminSettingsDefaultsTitle,
      padded: true,
      children: [
        DropdownButtonFormFieldCompat<String>(
          // The field keeps its own value; start fresh after each load/save.
          key: ObjectKey(payload),
          initialValue: _defaultPlan,
          isExpanded: true,
          isDense: true,
          decoration: fieldDecoration.copyWith(
            labelText: l10n.adminSettingsDefaultPlanLabel,
            prefixIcon: const Icon(Icons.card_membership_outlined),
          ),
          items: [
            for (final plan in plans)
              DropdownMenuItem(
                value: plan,
                child: Text(adminPlanLabel(plan, l10n)),
              ),
          ],
          onChanged: _saving
              ? null
              : (value) => setState(() => _defaultPlan = value ?? 'FREE'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _childLimitController,
          enabled: !_saving,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          decoration: fieldDecoration.copyWith(
            labelText: l10n.adminSettingsDefaultChildLimitLabel,
            helperText: l10n.adminSettingsChildLimitHint,
            prefixIcon: const Icon(Icons.child_care_outlined),
          ),
        ),
        const SizedBox(height: 20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _saving || !_defaultsChanged
                ? null
                : () => _save({
                      'defaults': {
                        'default_plan': _defaultPlan,
                        'default_child_limit': _childLimit,
                      },
                    }),
            style: _naturalSize,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded, size: 18),
            label: Text(l10n.save),
          ),
        ),
      ],
    );

    final switches = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        access,
        if (flags != null) ...[const SizedBox(height: 20), flags],
      ],
    );

    return [
      if (maintenance) ...[
        _Banner(text: l10n.adminSettingsMaintenanceOn),
        const SizedBox(height: 16),
      ],
      if (lastChange != null) ...[
        Text(
          l10n.adminSettingsLastChange(adminDateLabel(context, lastChange)),
          style:
              theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
      ],
      if (wide)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: switches),
            const SizedBox(width: 20),
            Expanded(flex: 5, child: defaults),
          ],
        )
      else ...[
        switches,
        const SizedBox(height: 20),
        defaults,
      ],
    ];
  }

  static IconData _flagIcon(String key) => switch (key) {
        'support_center' => Icons.support_agent_rounded,
        'analytics_dashboard' => Icons.insights_rounded,
        'cms' => Icons.auto_stories_outlined,
        _ => Icons.flag_outlined,
      };
}

/// A titled, bordered group of settings.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
    this.padded = false,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  /// Form fields want room around them; switch rows bring their own.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final body = padded
        ? children
        : [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: cs.outlineVariant),
              child,
            ],
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: padded
              ? const EdgeInsets.all(18)
              : const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: body,
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: tone.withValuesCompat(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: tone),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: hint == null
          ? null
          : Text(
              hint!,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValuesCompat(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.error.withValuesCompat(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.build_rounded, size: 20, color: cs.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
