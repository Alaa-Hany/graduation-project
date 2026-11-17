import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/services/content_service.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/parent_design_system.dart';
import 'package:kinder_world/router.dart';

class ParentAboutScreen extends ConsumerStatefulWidget {
  const ParentAboutScreen({super.key});

  @override
  ConsumerState<ParentAboutScreen> createState() => _ParentAboutScreenState();
}

class _ParentAboutScreenState extends ConsumerState<ParentAboutScreen> {
  late final Future<PackageInfo> _packageInfo;
  late Future<String> _aboutTextFuture;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
    _aboutTextFuture = _fetchAbout();
  }

  Future<String> _fetchAbout() async {
    return ref.read(contentServiceProvider).getAbout();
  }

  void _openLegal(String type) {
    switch (type) {
      case 'terms':
        context.push(Routes.parentTerms);
        break;
      case 'privacy':
        context.push(Routes.parentPrivacyPolicy);
        break;
      case 'coppa':
        context.push(Routes.parentCoppa);
        break;
      default:
        context.push(Routes.parentTerms);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final side = parentSidePadding(context);
    // A scrolling page: the old fixed column with a Spacer could run out of
    // room on a short phone.
    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: parentSubPageAppBar(context, title: l10n.parentAbout),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 20, side, 24),
        children: [
          ParentCard(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colors.primary.withValuesCompat(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 38,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.aboutAppName,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                FutureBuilder<PackageInfo>(
                  future: _packageInfo,
                  builder: (context, snapshot) {
                    final label = snapshot.hasData
                        ? l10n.versionBuildLabel(
                            snapshot.data!.version,
                            snapshot.data!.buildNumber,
                          )
                        : l10n.loadingVersion;
                    return Text(
                      label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                FutureBuilder<String>(
                  future: _aboutTextFuture,
                  builder: (context, snapshot) {
                    final raw = snapshot.data;
                    final text = (raw == null)
                        ? l10n.loading
                        : raw.isEmpty
                            ? l10n.aboutFallbackText
                            : raw;
                    return Text(
                      text,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Legal pages as a settings list with chevrons, like the settings
          // page, instead of three outlined buttons.
          ParentSettingsGroup(
            tiles: [
              ParentSettingsTile(
                icon: Icons.description_outlined,
                iconColor: colors.primary,
                title: l10n.termsOfService,
                onTap: () => _openLegal('terms'),
              ),
              ParentSettingsTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: colors.primary,
                title: l10n.privacyPolicy,
                onTap: () => _openLegal('privacy'),
              ),
              ParentSettingsTile(
                icon: Icons.child_care_rounded,
                iconColor: colors.primary,
                title: l10n.legalCoppaTitle,
                showDivider: false,
                onTap: () => _openLegal('coppa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
