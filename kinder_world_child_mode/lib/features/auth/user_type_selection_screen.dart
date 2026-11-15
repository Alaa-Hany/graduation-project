import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/app.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';

class UserTypeSelectionScreen extends ConsumerStatefulWidget {
  const UserTypeSelectionScreen({super.key});

  @override
  ConsumerState<UserTypeSelectionScreen> createState() =>
      _UserTypeSelectionScreenState();
}

class _UserTypeSelectionScreenState
    extends ConsumerState<UserTypeSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _panelsController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _parentFade;
  late Animation<Offset> _parentSlide;
  late Animation<double> _childFade;
  late Animation<Offset> _childSlide;

  String? _pressedPanel;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _panelsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _parentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _panelsController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );
    _parentSlide = Tween<Offset>(
      begin: const Offset(-0.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _panelsController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    ));

    _childFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _panelsController,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
      ),
    );
    _childSlide = Tween<Offset>(
      begin: const Offset(0.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _panelsController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _headerController.forward();
      _panelsController.forward();
    });
    Future<void>.microtask(() async {
      try {
        final secureStorage = ref.read(secureStorageProvider);
        if (secureStorage.hasCachedParentPinVerification &&
            !secureStorage.cachedSessionSnapshot.parentPinVerified) {
          return;
        }
        await secureStorage.clearParentPinVerification();
      } catch (_) {
        // Some isolated widget tests render this screen without app-level overrides.
      }
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _panelsController.dispose();
    super.dispose();
  }

  Future<void> _selectUserType(String userType) async {
    if (_pressedPanel != null) {
      return;
    }
    setState(() => _pressedPanel = userType);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (!mounted) return;

    final secureStorage = ref.read(secureStorageProvider);
    final authToken = secureStorage.hasCachedSessionSnapshot
        ? secureStorage.cachedSessionSnapshot.authToken
        : await secureStorage.getAuthToken();
    final userRole = secureStorage.hasCachedSessionSnapshot
        ? secureStorage.cachedSessionSnapshot.userRole
        : await secureStorage.getUserRole();
    final childSession = userType == 'child'
        ? (secureStorage.hasCachedSessionSnapshot
            ? secureStorage.cachedSessionSnapshot.childSession
            : await secureStorage.getChildSession())
        : null;

    if (!mounted) return;

    final isAuthenticated = authToken != null && authToken.isNotEmpty;
    if (userType == 'parent') {
      context.go(
        isAuthenticated && userRole == 'parent'
            ? Routes.parentDashboard
            : Routes.parentLogin,
      );
      return;
    }

    context.go(
      isAuthenticated && userRole == 'child' && childSession != null
          ? Routes.childHome
          : Routes.childLogin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.authTheme;
    final textTheme = context.text;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final container = ProviderScope.containerOf(context, listen: false);
        await container
            .read(appNavigationControllerProvider)
            .handleSystemBack(context);
      },
      child: Scaffold(
        backgroundColor: auth.pageBackground,
        body: SafeArea(
          child: KwMaxWidth(
            maxWidth: 560,
            child: Column(
              children: [
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: IconButton(
                              onPressed: () =>
                                  context.appBack(fallback: Routes.welcome),
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              icon: const BackButtonIcon(),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.whoIsUsingKinderWorld,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium?.copyWith(
                              color: auth.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.selectUserTypeSubtitle,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              color: auth.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        // Child first: it is the door most visitors use, and
                        // the only one a child should be drawn to.
                        Flexible(
                          flex: 6,
                          child: FadeTransition(
                            opacity: _childFade,
                            child: SlideTransition(
                              position: _childSlide,
                              child: _ChildDoor(
                                title: l10n.childMode,
                                description: l10n.childModeDescription,
                                onTap: () => _selectUserType('child'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Flexible(
                          flex: 4,
                          child: FadeTransition(
                            opacity: _parentFade,
                            child: SlideTransition(
                              position: _parentSlide,
                              child: _ParentDoor(
                                title: l10n.parentMode,
                                description: l10n.parentModeDescription,
                                onTap: () => _selectUserType('parent'),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Child entry: the splash sky with the two kids. Bright and big.
class _ChildDoor extends StatelessWidget {
  const _ChildDoor({
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      child: StickerCard(
        onTap: onTap,
        semanticLabel: title,
        color: ChildPalette.skyTop,
        edgeColor: ChildPalette.violet.edge,
        padding: EdgeInsets.zero,
        clip: true,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ChildPalette.skyTop, ChildPalette.skyBottom],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final mascotHeight =
                  (constraints.maxHeight * 0.78).clamp(90.0, 260.0);
              return Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.xxl,
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: ChildPalette.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: ChildPalette.violet.fill,
                                size: 22,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyLarge?.copyWith(
                              color: ChildPalette.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.md,
                    ),
                    child: KwMascot(height: mascotHeight),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Parent entry: quiet surface card, no gradient.
class _ParentDoor extends StatelessWidget {
  const _ParentDoor({
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 140),
      child: KwPressable(
        onTap: onTap,
        semanticLabel: title,
        focusRadius: AppRadius.lg,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Icon(
                      Icons.shield_rounded,
                      color: scheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
