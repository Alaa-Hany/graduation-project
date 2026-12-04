import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/achievement.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/avatar_view.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/profile/child_profile_screen.dart';
import 'package:kinder_world/router.dart' show Routes;

/// The child's own page: avatar, level, numbers, goals, interests and the
/// doors to achievements, the store, levels and settings. Sticker-book look
/// on the sky background, like the other child pages.
class ChildProfileOverviewScreen extends ConsumerWidget {
  const ChildProfileOverviewScreen({super.key});

  static const int _dailyTarget = 3;
  static const int _weeklyTarget = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final child = ref.watch(currentChildProvider);
    final isLoading = ref.watch(childLoadingProvider);
    final error = ref.watch(childErrorProvider);

    if (isLoading) {
      return _ProfileFrame(
        title: l10n.profile,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (child == null) {
      final message = error?.isNotEmpty == true ? error! : l10n.noChildSelected;
      return _ProfileFrame(
        title: l10n.profile,
        child: _NoChildState(message: message),
      );
    }

    final childId = ref.watch(currentChildIdProvider) ?? '';
    final todayAsync = ref.watch(currentChildTodayProgressProvider);
    final weeklyAsync = ref.watch(weeklySummaryProvider(childId));
    final liveXp = ref.watch(currentXPProvider);
    final liveLevel = ref.watch(currentLevelProvider);
    final liveStreak = ref.watch(currentStreakProvider);
    final liveProgress = ref.watch(levelProgressProvider);
    final todayDone = todayAsync.valueOrNull?.length ?? 0;
    final weeklyDone =
        (weeklyAsync.valueOrNull?['totalActivities'] as int?) ?? 0;

    void openAvatarPicker() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SettingsAvatarSelectionScreen(),
        ),
      );
    }

    return ChildSkyPage(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(childSessionControllerProvider.notifier).refreshProfile(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ChildPageHeader(title: l10n.profile),
            const SizedBox(height: 20),
            _HeroCard(
              name: child.name.isNotEmpty ? child.name : child.id,
              avatarId: child.avatar,
              avatarPath: child.avatarPath,
              level: liveLevel,
              onCustomize: openAvatarPicker,
            ),
            const SizedBox(height: 14),
            _LevelCard(
              xp: liveXp,
              level: liveLevel,
              progress: liveProgress,
            ),
            const SizedBox(height: 14),
            _StatRow(
              tiles: [
                _StatData(
                  icon: Icons.star_rounded,
                  accent: ChildPalette.sun,
                  value: '$liveXp',
                  label: l10n.xp,
                ),
                _StatData(
                  icon: Icons.local_fire_department_rounded,
                  accent: ChildPalette.pink,
                  value: '$liveStreak',
                  label: l10n.streak,
                ),
                _StatData(
                  icon: Icons.check_circle_rounded,
                  accent: ChildPalette.leaf,
                  value: '${child.activitiesCompleted}',
                  label: l10n.activities,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _GoalsCard(
              title: l10n.yourProgress,
              goals: [
                _GoalData(
                  label: l10n.dailyGoal,
                  done: todayDone,
                  target: _dailyTarget,
                  accent: ChildPalette.leaf,
                ),
                _GoalData(
                  label: l10n.weeklyChallenge,
                  done: weeklyDone,
                  target: _weeklyTarget,
                  accent: ChildPalette.teal,
                ),
              ],
            ),
            if (child.interests.isNotEmpty) ...[
              const SizedBox(height: 14),
              _InterestsCard(
                title: l10n.yourInterests,
                interests: child.interests,
              ),
            ],
            const SizedBox(height: 24),
            _DoorGrid(
              doors: [
                _DoorData(
                  icon: Icons.emoji_events_rounded,
                  label: l10n.gamificationSeeAllAchievements,
                  accent: ChildPalette.violet,
                  onTap: () => context.push(Routes.childAchievements),
                ),
                _DoorData(
                  icon: Icons.storefront_rounded,
                  label: l10n.rewardStoreTitle,
                  accent: ChildPalette.pink,
                  onTap: () => context.push(Routes.childStore),
                ),
                _DoorData(
                  icon: Icons.timeline_rounded,
                  label: l10n.levels,
                  accent: ChildPalette.sun,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChildLevelsScreen(
                          currentLevel: liveLevel,
                          coins: liveXp,
                        ),
                      ),
                    );
                  },
                ),
                _DoorData(
                  icon: Icons.settings_rounded,
                  label: l10n.settings,
                  accent: ChildPalette.teal,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ChildSettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Frame for the loading and no-child states ───────────────────────────

class _ProfileFrame extends StatelessWidget {
  const _ProfileFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ChildSkyPage(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: ChildPageHeader(title: title),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NoChildState extends StatelessWidget {
  const _NoChildState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KwMascot(height: 140),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: ChildPalette.text(brightness),
                    ),
              ),
              const SizedBox(height: 20),
              StickerButton(
                label: l10n.login,
                icon: Icons.login_rounded,
                onPressed: () => context.go(Routes.childLogin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Avatar and name ──────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.name,
    required this.avatarId,
    required this.avatarPath,
    required this.level,
    required this.onCustomize,
  });

  final String name;
  final String? avatarId;
  final String? avatarPath;
  final int level;
  final VoidCallback onCustomize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    const ring = ChildPalette.violet;

    return StickerCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        children: [
          KwPressable(
            onTap: onCustomize,
            semanticLabel: l10n.customizeProfile,
            focusRadius: 80,
            child: SizedBox(
              width: 132,
              height: 140,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    width: 128,
                    height: 128,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ring.fill,
                      border: Border.all(color: ring.edge, width: 3),
                    ),
                    child: AvatarView(
                      avatarId: avatarId,
                      avatarPath: avatarPath,
                      radius: 56,
                      backgroundColor:
                          ChildPalette.sun.fill.withValuesCompat(alpha: 0.35),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: _Pill(
                        text: l10n.levelLabel(level),
                        accent: ChildPalette.sun,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.childHeading(
              textTheme.headlineMedium?.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: ChildPalette.text(brightness),
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.levelExplorer(level),
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: ChildPalette.textSoft(brightness),
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: StickerButton(
              label: l10n.customizeProfile,
              icon: Icons.auto_awesome_rounded,
              accent: ChildPalette.teal,
              onPressed: onCustomize,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.accent});

  final String text;
  final ChildAccent accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: accent.fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.edge, width: 2),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: accent.onFill,
            ),
      ),
    );
  }
}

// ── Level progress ───────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.xp,
    required this.level,
    required this.progress,
  });

  final int xp;
  final int level;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    const accent = ChildPalette.violet;
    final toNext = LevelThresholds.xpToNextLevel(xp);
    final inLevel = LevelThresholds.xpInCurrentLevel(xp);
    final range = LevelThresholds.xpRangeForCurrentLevel(xp);

    return MergeSemantics(
      child: StickerCard(
        color: accent.fill,
        edgeColor: accent.edge,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.gamificationLevelTitle(level),
                    style: AppFonts.childHeading(
                      textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: accent.onFill,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (range > 0)
                  _Fraction(
                    '$inLevel / $range',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent.onFill,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 14,
                backgroundColor: accent.onFill.withValuesCompat(alpha: 0.22),
                valueColor: AlwaysStoppedAnimation<Color>(
                  ChildPalette.sun.fill,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              toNext <= 0
                  ? l10n.gamificationMaxLevel
                  : l10n.gamificationXpToLevel(
                      toNext,
                      // Same source as the XP left, so the two agree.
                      LevelThresholds.levelForXP(xp) + 1,
                    ),
              style: textTheme.bodyMedium?.copyWith(
                color: accent.onFill,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A count like "3 / 10". Laid out left to right so Arabic pages do not
/// flip it to "10 / 3".
class _Fraction extends StatelessWidget {
  const _Fraction(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: style),
    );
  }
}

// ── Numbers ──────────────────────────────────────────────────────────────

class _StatData {
  const _StatData({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final ChildAccent accent;
  final String value;
  final String label;
}

/// Three numbers side by side, each with its name under it.
class _StatRow extends StatelessWidget {
  const _StatRow({required this.tiles});

  final List<_StatData> tiles;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: MergeSemantics(
                child: StickerCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: tiles[i].accent.fill.withValuesCompat(
                                alpha: 0.22,
                              ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          tiles[i].icon,
                          size: 24,
                          color: brightness == Brightness.dark
                              ? tiles[i].accent.fill
                              : tiles[i].accent.edge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tiles[i].value,
                          style: AppFonts.childHeading(
                            textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: ChildPalette.text(brightness),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        tiles[i].label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ChildPalette.textSoft(brightness),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Goals ────────────────────────────────────────────────────────────────

class _GoalData {
  const _GoalData({
    required this.label,
    required this.done,
    required this.target,
    required this.accent,
  });

  final String label;
  final int done;
  final int target;
  final ChildAccent accent;
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.title, required this.goals});

  final String title;
  final List<_GoalData> goals;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    // The empty part of the bar must show on the dark card too.
    final track = brightness == Brightness.dark
        ? const Color(0xFF3A4378)
        : const Color(0xFFE6E9F8);

    return StickerCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(text: title),
          for (final goal in goals) ...[
            const SizedBox(height: 16),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          goal.label,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ChildPalette.text(brightness),
                          ),
                        ),
                      ),
                      _Fraction(
                        '${goal.done} / ${goal.target}',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: ChildPalette.textSoft(brightness),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (goal.done / goal.target).clamp(0.0, 1.0),
                      minHeight: 12,
                      backgroundColor: track,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(goal.accent.fill),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Interests ────────────────────────────────────────────────────────────

class _InterestsCard extends StatelessWidget {
  const _InterestsCard({required this.title, required this.interests});

  final String title;
  final List<String> interests;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    const accents = ChildPalette.accents;

    return StickerCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(text: title),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, interest) in interests.indexed)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: accents[i % accents.length].fill.withValuesCompat(
                          alpha: brightness == Brightness.dark ? 0.30 : 0.22,
                        ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accents[i % accents.length].edge,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    interest,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: ChildPalette.text(brightness),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Semantics(
      header: true,
      child: Text(
        text,
        style: AppFonts.childHeading(
          Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: ChildPalette.text(brightness),
                height: 1.2,
              ),
        ),
      ),
    );
  }
}

// ── Doors to the other pages ─────────────────────────────────────────────

class _DoorData {
  const _DoorData({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final ChildAccent accent;
  final VoidCallback onTap;
}

/// Big coloured tiles: two per row on a phone, four in one row when there
/// is room.
class _DoorGrid extends StatelessWidget {
  const _DoorGrid({required this.doors});

  final List<_DoorData> doors;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final perRow = constraints.maxWidth >= 640 ? 4 : 2;
        final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final door in doors)
              SizedBox(
                width: width,
                child: StickerCard(
                  onTap: door.onTap,
                  semanticLabel: door.label,
                  color: door.accent.fill,
                  edgeColor: door.accent.edge,
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: 96,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: door.accent.onFill
                                  .withValuesCompat(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              door.icon,
                              size: 28,
                              color: door.accent.onFill,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            door.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: door.accent.onFill,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
