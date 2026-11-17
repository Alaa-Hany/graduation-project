import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/providers/locale_provider.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/parent_design_system.dart';

class ParentLanguageScreen extends ConsumerStatefulWidget {
  const ParentLanguageScreen({super.key});

  @override
  ConsumerState<ParentLanguageScreen> createState() =>
      _ParentLanguageScreenState();
}

class _ParentLanguageScreenState extends ConsumerState<ParentLanguageScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentLocale = ref.watch(localeProvider);

    final languages = [
      {
        'code': 'en',
        'name': l10n.english,
        'flag': 'EN',
      },
      {
        'code': 'ar',
        'name': l10n.arabic,
        'flag': 'AR',
      },
    ];

    final side = parentSidePadding(context);
    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      appBar: parentSubPageAppBar(context, title: l10n.language),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 20, side, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chooseLanguageSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              // Calm rows like the theme page: the picked one gets a light
              // tint, a coloured edge and a tick (it used to fill solid
              // blue with a 32-point "EN" / "AR" as a flag).
              ...languages.map((language) {
                final isSelected =
                    currentLocale.languageCode == language['code'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    child: Material(
                      color: isSelected
                          ? colors.primary.withValuesCompat(alpha: 0.08)
                          : colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? colors.primary
                              : colors.outlineVariant
                                  .withValuesCompat(alpha: 0.6),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          ref
                              .read(localeProvider.notifier)
                              .setLanguageCode(language['code']!);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              // Language code in a small round badge.
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: colors.primary
                                      .withValuesCompat(alpha: 0.10),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  language['flag']!,
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  language['name']!,
                                  style: TextStyle(
                                    fontSize: AppConstants.fontSize,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? colors.primary
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 22,
                                color: isSelected
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    context.pop();
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.continueText,
                    style: const TextStyle(
                      fontSize: AppConstants.fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
