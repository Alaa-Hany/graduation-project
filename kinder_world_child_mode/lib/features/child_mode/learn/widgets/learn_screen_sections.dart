part of '../learn_screen.dart';

class _LearnSearchField extends StatelessWidget {
  const _LearnSearchField({
    required this.onChanged,
    this.onSubmitted,
    this.hintText,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Defaults to the learn page's "search pages" hint.
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText ?? AppLocalizations.of(context)!.searchPages,
        prefixIcon: const Icon(Icons.search),
        filled: true,
        // On the sky background the field is a card, like the rest.
        fillColor: ChildPalette.card(Theme.of(context).brightness),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _LearnContentErrorCard extends StatelessWidget {
  const _LearnContentErrorCard({
    required this.errorText,
    required this.onRetry,
  });

  final String errorText;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            color: colors.onErrorContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                  ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }
}

/// Page heading: what this tab is, and one inviting line under it.
class _LearnTitle extends StatelessWidget {
  const _LearnTitle();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.learn,
          style: AppFonts.childHeading(
            textTheme.headlineMedium?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: ChildPalette.text(brightness),
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.letsExploreAndLearn,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: ChildPalette.textSoft(brightness),
          ),
        ),
      ],
    );
  }
}

/// Top row of every page inside Learn: one back button and the page name, the
/// same shape and colour everywhere.
class _LearnPageHeader extends StatelessWidget {
  const _LearnPageHeader({required this.title, this.trailing});

  final String title;

  /// Optional action at the end of the row (a game's sound toggle, for one).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Row(
      children: [
        Material(
          color: ChildPalette.card(brightness),
          shape: const CircleBorder(),
          elevation: 1,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            color: ChildPalette.text(brightness),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            // Long names (CMS categories, methods) wrap instead of being cut.
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.childHeading(
              Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: ChildPalette.text(brightness),
                    height: 1.2,
                  ),
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Sky background and a capped width for a page inside Learn whose body keeps
/// its own layout.
class _LearnSkyPage extends StatelessWidget {
  const _LearnSkyPage({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChildSkyBackground(
        child: SafeArea(child: KwMaxWidth(child: body)),
      ),
    );
  }
}

/// Shared frame of the four category pages (educational, behavioural,
/// skillful, entertaining): sky background, a back button, the category name
/// and one inviting line, then the page's own list or grid.
class _LearnAxisScaffold extends StatelessWidget {
  const _LearnAxisScaffold({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: ChildSkyBackground(
        child: SafeArea(
          child: KwMaxWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LearnPageHeader(title: title),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration:
                            BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          subtitle,
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: ChildPalette.textSoft(brightness),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Picture cards of a category page: two per row on a phone, more on a wide
/// screen, never stretched.
const SliverGridDelegate _learnCardGridDelegate =
    SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 180,
  crossAxisSpacing: 16,
  mainAxisSpacing: 16,
  childAspectRatio: 1.0,
);

class _LearnResultsGrid extends StatelessWidget {
  const _LearnResultsGrid({
    required this.results,
    required this.activities,
    required this.publicCategories,
    required this.localizedTitleBuilder,
    required this.onOpenSearchResult,
    required this.onOpenCategory,
  });

  final List<Map<String, dynamic>> results;
  final List<Activity> activities;
  final List<PublicContentCategory> publicCategories;
  final String Function(String title) localizedTitleBuilder;
  final ValueChanged<Map<String, dynamic>> onOpenSearchResult;
  final ValueChanged<String> onOpenCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.noPagesFound,
          style:
              TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      // Cards keep a phone-like size: two per row on a phone, more on a wide
      // screen instead of two stretched ones.
      gridDelegate: _learnCardGridDelegate,
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        if (result.containsKey('image')) {
          return _LearnCategoryCard(
            title: localizedTitleBuilder(result['title'] as String),
            imagePath: result['image'] as String,
            color: result['color'] as Color,
            availableCount: _availableCountForAxis(result['route'] as String),
            onTap: () => onOpenCategory(result['route'] as String),
          );
        }

        return _LearnSearchResultCard(
          title: localizedTitleBuilder(result['title'] as String),
          onTap: () => onOpenSearchResult(result),
        );
      },
    );
  }

  int _availableCountForAxis(String axisKey) {
    final activityCount =
        activities.where((activity) => activity.aspect == axisKey).length;
    final cmsCount = publicCategories
        .where((category) => category.axisKey == axisKey)
        .fold<int>(
          0,
          (total, category) =>
              total + category.contentCount + category.quizCount,
        );
    return activityCount + cmsCount;
  }
}

class _LearnSearchResultCard extends StatelessWidget {
  const _LearnSearchResultCard({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValuesCompat(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppConstants.fontSize,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnCategoryCard extends StatelessWidget {
  const _LearnCategoryCard({
    required this.title,
    required this.imagePath,
    required this.color,
    required this.onTap,
    this.availableCount = 0,
    this.compactTitle = false,
  });

  final String title;
  final String imagePath;
  final Color color;
  final int availableCount;
  final VoidCallback onTap;

  /// Longer names (inside a category) take two smaller lines instead of one.
  final bool compactTitle;

  static const double _radius = 24;

  @override
  Widget build(BuildContext context) {
    return KwPressable(
      onTap: onTap,
      semanticLabel: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            BoxShadow(
              color: color.withValuesCompat(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The card's own colour shows until the picture is decoded (and
              // if it fails), instead of a black tile.
              ColoredBox(color: Color.lerp(color, Colors.white, 0.55)!),
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || reduceMotionOf(context)) {
                    return child;
                  }
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: child,
                  );
                },
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(Icons.auto_stories, size: 48, color: color),
                ),
              ),
              // Only the bottom part darkens, enough for the white title; the
              // rest of the picture keeps its own colours.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.55, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withValuesCompat(alpha: 0.62),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: compactTitle ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.childHeading(
                      TextStyle(
                        fontSize: compactTitle ? 17 : 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                        // Keeps a wrapped first line readable where the
                        // overlay is still light.
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (availableCount > 0)
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValuesCompat(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_stories, size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(
                          '$availableCount',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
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
    );
  }
}
