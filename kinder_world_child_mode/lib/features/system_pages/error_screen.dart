import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/features/system_pages/widgets/system_page_layout.dart';
import 'package:kinder_world/router.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

class ErrorScreen extends StatelessWidget {
  /// A short, readable reason. Ignored when [notFound] is true: the router's
  /// raw exception text is not something to show a family.
  final String error;

  /// The router found no page for the address.
  final bool notFound;

  const ErrorScreen({
    super.key,
    required this.error,
    this.notFound = false,
  });

  void _retryCurrentRoute(BuildContext context) {
    final currentUri = GoRouterState.of(context).uri.toString();
    context.go(currentUri);
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/child/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final tint = notFound ? colors.primary : colors.error;
    final reason = error.trim();
    final showReason = !notFound &&
        reason.isNotEmpty &&
        reason != l10n.unexpectedError &&
        reason != l10n.oopsSomethingWentWrong;

    final backButton = notFound
        ? FilledButton.icon(
            onPressed: () => _goBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(l10n.goBack),
            style: _buttonStyle(textTheme),
          )
        : OutlinedButton.icon(
            onPressed: () => _goBack(context),
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(l10n.goBack),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: BorderSide(color: colors.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          );

    return SystemPageLayout(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        leading: const AppBackButton(
          fallback: Routes.welcome,
          icon: Icons.arrow_back,
          iconSize: 24,
        ),
      ),
      illustration: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: tint.withValuesCompat(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          notFound ? Icons.explore_off_rounded : Icons.cloud_off_rounded,
          size: 56,
          color: tint,
        ),
      ),
      title: notFound ? l10n.pageNotFound : l10n.oopsSomethingWentWrong,
      subtitle: notFound ? l10n.notFoundSubtitle : l10n.errorScreenSubtitle,
      body: showReason
          ? SystemInfoCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      reason,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
      actions: [
        if (!notFound) ...[
          FilledButton.icon(
            onPressed: () => _retryCurrentRoute(context),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.tryAgain),
            style: _buttonStyle(textTheme),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        backButton,
      ],
    );
  }

  ButtonStyle _buttonStyle(TextTheme textTheme) => FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      );
}
