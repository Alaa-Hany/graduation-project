import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/providers/locale_provider.dart';
import 'package:kinder_world/core/providers/app_launch_provider.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/widgets/auth_design_system.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';

class LanguageSelectionScreen extends ConsumerStatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  ConsumerState<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState
    extends ConsumerState<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectLanguage(String code) {
    ref.read(localeProvider.notifier).setLanguageCode(code);
  }

  Future<void> _continue() async {
    final currentLocale = ref.read(localeProvider);
    await ref
        .read(appLaunchProvider)
        .ensureLocaleSaved(currentLocale.languageCode);
    if (!mounted) return;
    context.go(Routes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);
    final auth = context.authTheme;
    final textTheme = context.text;

    return Scaffold(
      backgroundColor: auth.pageBackground,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: KwMaxWidth(
                maxWidth: AppBreakpoints.formMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    const Center(
                      child: KwMascot(
                        height: 150,
                        motion: KwMascotMotion.wave,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      l10n.chooseLanguageTitle,
                      style: textTheme.headlineMedium?.copyWith(
                        color: auth.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.chooseLanguageSubtitle,
                      style: textTheme.bodyLarge?.copyWith(
                        color: auth.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                    _LanguageCard(
                      badge: 'En',
                      name: l10n.english,
                      nativeName: l10n.languageEnglishNativeName,
                      isSelected: currentLocale.languageCode == 'en',
                      onTap: () => _selectLanguage('en'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _LanguageCard(
                      badge: 'ع',
                      name: l10n.arabic,
                      nativeName: l10n.languageArabicNativeName,
                      isSelected: currentLocale.languageCode == 'ar',
                      onTap: () => _selectLanguage('ar'),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),
                    AuthPrimaryButton(
                      label: l10n.continueText,
                      onPressed: _continue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.badge,
    required this.name,
    required this.nativeName,
    required this.isSelected,
    required this.onTap,
  });

  /// A letter from the language's own script. Flag emoji depend on a font
  /// that loads late on the web (they showed as empty boxes), and a language
  /// is not a country.
  final String badge;
  final String name;
  final String nativeName;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final auth = context.authTheme;
    final colors = context.colors;
    final textTheme = context.text;
    final showSecondName = name != nativeName;

    return Semantics(
      button: true,
      selected: isSelected,
      label: nativeName,
      child: Material(
        color: isSelected
            ? auth.brand.withValuesCompat(alpha: 0.08)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: isSelected ? auth.brand : auth.inputBorder,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: isSelected ? auth.brand : colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: ExcludeSemantics(
                        child: Text(
                          badge,
                          style: textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? colors.onPrimary
                                : colors.onPrimaryContainer,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nativeName,
                        style: textTheme.titleMedium?.copyWith(
                          color: auth.textPrimary,
                        ),
                      ),
                      if (showSecondName)
                        Text(
                          name,
                          style: textTheme.bodyMedium?.copyWith(
                            color: auth.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: isSelected ? auth.brand : auth.inputBorder,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
