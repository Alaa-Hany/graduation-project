// ignore_for_file: prefer_const_constructors
import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/models/achievement.dart';
import 'package:kinder_world/core/models/activity.dart';
import 'package:kinder_world/core/models/public_content.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/services/gamification_service.dart';
import 'package:kinder_world/core/providers/content_controller.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/repositories/public_content_repository.dart';
import 'package:kinder_world/core/services/sound_effects_service.dart';
import 'package:kinder_world/core/theme/app_colors.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/widgets/child_header.dart';
import 'package:kinder_world/core/widgets/child_safe_ui.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/core/widgets/cloudinary_video_player_view.dart';
import 'package:kinder_world/features/child_mode/learn/data/learn_catalog.dart';
import 'package:kinder_world/features/child_mode/learn/coloring_gallery_screen.dart';
import 'package:kinder_world/routing/route_paths.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

part 'widgets/learn_screen_sections.dart';
part 'learn_support_screens.dart';
part 'arcade_fun_games.dart';
part 'puzzle_world_game.dart';
part 'memory_match_game.dart';

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  String _searchQuery = '';

  List<Map<String, dynamic>> get _categories => learnCategories;
  List<Map<String, String>> get _searchItems => learnSearchItems;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<double>(
      begin: 0.96,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contentState = ref.watch(contentControllerProvider);
    final publicCategoriesState = ref.watch(publicContentCategoriesProvider);
    final publicCategories =
        publicCategoriesState.valueOrNull ?? const <PublicContentCategory>[];
    final searchEntries =
        _buildSearchEntries(contentState.activities, publicCategories);
    final results =
        _filterSearchResults(contentState.activities, searchEntries);

    final isLoading =
        (contentState.isLoading && contentState.activities.isEmpty) ||
            publicCategoriesState.isLoading;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          // A small settle-in; none at all when the child asked for less
          // motion.
          scale: reduceMotionOf(context) ? 1.0 : _slideAnimation.value,
          child: child,
        );
      },
      child: Scaffold(
        body: ChildSkyBackground(
          child: SafeArea(
            child: KwMaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The page says what it is. The greeting and level live
                    // on the home screen only.
                    const _LearnTitle(),
                    const SizedBox(height: 16),
                    _LearnSearchField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      onSubmitted: (value) =>
                          _handleSubmittedQuery(context, value, searchEntries),
                    ),
                    const SizedBox(height: 16),
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: LinearProgressIndicator(),
                      ),
                    if (contentState.error != null &&
                        contentState.activities.isEmpty) ...[
                      _LearnContentErrorCard(
                        errorText: contentState.error!,
                        onRetry: () {
                          ref
                              .read(contentControllerProvider.notifier)
                              .loadAllActivities();
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    Expanded(
                      child: _LearnResultsGrid(
                        results: results,
                        activities: contentState.activities,
                        publicCategories: publicCategories,
                        localizedTitleBuilder: (title) =>
                            _localizedSearchTitle(context, title),
                        onOpenSearchResult: (result) =>
                            _openSearchResult(context, result),
                        onOpenCategory: (route) =>
                            _openCategory(context, route),
                      ),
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

  void _handleSubmittedQuery(
    BuildContext context,
    String value,
    List<Map<String, dynamic>> searchEntries,
  ) {
    final query = value.trim().toLowerCase();
    if (query.isEmpty) return;

    final match = searchEntries.firstWhere(
      (entry) => (entry['title'] as String).toLowerCase() == query,
      orElse: () => <String, dynamic>{},
    );
    if (match.isNotEmpty) {
      _openSearchResult(context, match);
    }
  }

  List<Map<String, dynamic>> _filterSearchResults(
    List<Activity> activities,
    List<Map<String, dynamic>> searchEntries,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _categories;
    }
    return searchEntries
        .where(
            (entry) => (entry['title'] as String).toLowerCase().contains(query))
        .toList();
  }

  void _openCategory(BuildContext context, String route) {
    Widget? screen;
    switch (route) {
      case 'educational':
        screen = const EducationalScreen();
        break;
      case 'behavioral':
        screen = const BehavioralScreen();
        break;
      case 'skillful':
        screen = const SkillfulScreen();
        break;
      case 'entertaining':
        screen = const EntertainingScreen();
        break;
    }
    if (screen == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen!),
    );
  }

  void _openSearchResult(BuildContext context, Map<String, dynamic> result) {
    final lessonId = result['lessonId']?.toString();
    if (lessonId != null && lessonId.isNotEmpty) {
      context.push('${Routes.childLearn}/lesson/$lessonId');
      return;
    }
    final categorySlug = result['categorySlug']?.toString();
    final axisKey = result['axisKey']?.toString();
    if (categorySlug != null &&
        categorySlug.isNotEmpty &&
        axisKey != null &&
        axisKey.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CmsCategoryContentScreen(
            categorySlug: categorySlug,
            axisKey: axisKey,
            title: result['title']?.toString() ?? categorySlug,
          ),
        ),
      );
      return;
    }
    _openCategory(context, result['route'] as String);
  }

  List<Map<String, dynamic>> _buildSearchEntries(
    List<Activity> activities,
    List<PublicContentCategory> publicCategories,
  ) {
    final entries = _searchItems
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: true);
    for (final category in publicCategories) {
      entries.add({
        'title': _categoryDisplayTitle(category),
        'route': category.axisKey,
        'axisKey': category.axisKey,
        'categorySlug': category.slug,
      });
    }
    for (final activity in activities) {
      entries.add({
        'title': activity.title,
        'route': activity.aspect,
        if (activity.type == ActivityTypes.lesson) 'lessonId': activity.id,
      });
    }
    return entries;
  }

  String _categoryDisplayTitle(PublicContentCategory category) {
    final locale = Localizations.localeOf(context).languageCode.toLowerCase();
    final preferred =
        locale.startsWith('ar') ? category.titleAr : category.titleEn;
    final fallback =
        locale.startsWith('ar') ? category.titleEn : category.titleAr;
    return preferred.trim().isNotEmpty ? preferred : fallback;
  }

  String _localizedSearchTitle(BuildContext context, String title) {
    final l10n = AppLocalizations.of(context)!;
    switch (title) {
      case 'Behavioral':
        return l10n.categoryBehavioral;
      case 'Educational':
        return l10n.categoryEducational;
      case 'Skillful':
        return l10n.categorySkillful;
      case 'Entertaining':
        return l10n.categoryEntertaining;
      default:
        return title;
    }
  }
}

/// Pauses a game's countdown timer and background music while its screen is
/// pushed off-stage by a bottom-nav tab switch.
///
/// The games live inside a `StatefulNavigationShell` branch, so switching tabs
/// (without pressing the back button) keeps the game widget alive in the
/// background. Without this guard the level timer keeps counting down and the
/// looping background music keeps playing even though the child has left the
/// game. go_router wraps inactive branches in a disabled [TickerMode], which we
/// read in [updateGameVisibility] to detect when the screen becomes hidden or
/// visible again.
mixin _GameVisibilityGuard<T extends StatefulWidget> on State<T> {
  bool _gameVisible = true;
  bool get isGameVisible => _gameVisible;

  /// Invoked (after the current frame) when the screen becomes visible again.
  void onGameBecameVisible() {}

  /// Invoked (after the current frame) when the screen is pushed off-stage.
  void onGameBecameHidden() {}

  /// Must be called from `build()` so visibility changes are observed.
  void updateGameVisibility(BuildContext context) {
    final visible = TickerMode.of(context);
    if (visible == _gameVisible) return;
    _gameVisible = visible;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (visible) {
        onGameBecameVisible();
      } else {
        onGameBecameHidden();
      }
    });
  }
}
