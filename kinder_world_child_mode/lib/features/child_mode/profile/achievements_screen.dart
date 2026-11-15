import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/achievement.dart' as gam;
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';

/// The child's level, badges and achievements on the sky background.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final child = ref.watch(currentChildProvider);
    final state = ref.watch(currentGamificationStateProvider);

    if (child == null || state == null) {
      return ChildSkyPage(
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: ChildPageHeader(title: l10n.achievements),
            ),
            Expanded(
              child: Center(
                child: child == null
                    ? Text(
                        l10n.noChildSelected,
                        style: TextStyle(
                          color: ChildPalette.text(
                            Theme.of(context).brightness,
                          ),
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          ],
        ),
      );
    }

    // No badges saved yet: show the whole set, locked, instead of 0/0 and an
    // empty section.
    final savedBadges = ref.watch(allBadgesProvider);
    final badges =
        savedBadges.isEmpty ? gam.AchievementCatalog.allBadges : savedBadges;
    final unlocked = state.unlockedAchievements;
    final locked = state.achievements.where((a) => !a.isUnlocked).toList();

    return ChildSkyPage(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(gamificationStateProvider.notifier).refresh(child.id),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ChildPageHeader(title: l10n.achievements),
            const SizedBox(height: 20),
            _LevelCard(state: state),
            const SizedBox(height: 14),
            _StatTiles(
              tiles: [
                _StatTileData(
                  icon: Icons.star_rounded,
                  accent: ChildPalette.sun,
                  value: '${state.totalXP}',
                  label: l10n.xp,
                ),
                _StatTileData(
                  icon: Icons.emoji_events_rounded,
                  accent: ChildPalette.violet,
                  value: '${state.unlockedCount}/${state.totalAchievements}',
                  label: l10n.achievements,
                ),
                _StatTileData(
                  icon: Icons.military_tech_rounded,
                  accent: ChildPalette.pink,
                  value: '${state.earnedBadges.length}/${badges.length}',
                  label: l10n.badges,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _StreakCard(streak: state.streak),
            const SizedBox(height: 28),
            _SectionTitle(
              title: l10n.badges,
              subtitle: l10n.achievementsCollectBadgesSubtitle,
            ),
            const SizedBox(height: 12),
            _BadgeGrid(badges: badges),
            const SizedBox(height: 28),
            _SectionTitle(
              title: l10n.achievementsUnlockedTitle,
              subtitle: l10n.achievementsUnlockedSubtitle,
            ),
            const SizedBox(height: 12),
            if (unlocked.isEmpty)
              _EmptyCard(
                icon: Icons.emoji_events_rounded,
                text: l10n.achievementsEmpty,
              )
            else
              _AchievementGrid(achievements: unlocked),
            const SizedBox(height: 28),
            _SectionTitle(
              title: l10n.achievementsUpcomingTitle,
              subtitle: l10n.achievementsUpcomingSubtitle,
            ),
            const SizedBox(height: 12),
            if (locked.isEmpty)
              _EmptyCard(
                icon: Icons.check_circle_rounded,
                text: l10n.achievementsAllUnlocked,
              )
            else
              _AchievementGrid(achievements: locked.take(10).toList()),
          ],
        ),
      ),
    );
  }
}

// ── Level ────────────────────────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.state});

  final gam.GamificationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    const accent = ChildPalette.violet;
    final toNext = state.xpToNextLevel;

    return StickerCard(
      color: accent.fill,
      edgeColor: accent.edge,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.onFill.withValuesCompat(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text(
              state.levelEmoji,
              style: const TextStyle(fontSize: 32),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.gamificationLevelTitle(state.level),
                  style: AppFonts.childHeading(
                    textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent.onFill,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.levelProgress.clamp(0.0, 1.0),
                    minHeight: 12,
                    backgroundColor:
                        accent.onFill.withValuesCompat(alpha: 0.22),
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
                          gam.LevelThresholds.levelForXP(state.totalXP) + 1,
                        ),
                  style: textTheme.bodyMedium?.copyWith(
                    color: accent.onFill,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Numbers ──────────────────────────────────────────────────────────────

class _StatTileData {
  const _StatTileData({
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

/// Each number has its name under it, so nothing has to be guessed from a
/// symbol (plan item 34).
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.tiles});

  final List<_StatTileData> tiles;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}

// ── Streak ───────────────────────────────────────────────────────────────

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    const fire = Color(0xFFFF7A3C);
    final nextMilestone = streak < 3
        ? 3
        : streak < 7
            ? 7
            : streak < 30
                ? 30
                : null;

    return MergeSemantics(
      child: StickerCard(
        edgeColor: const Color(0xFFE0582A),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: fire.withValuesCompat(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                color: fire,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.streak}: ${l10n.streakDaysBadge(streak)}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: ChildPalette.text(brightness),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    nextMilestone == null
                        ? l10n.streakOnFire(streak)
                        : l10n.unlockWithStreak(nextMilestone),
                    style: textTheme.bodyMedium?.copyWith(
                      color: ChildPalette.textSoft(brightness),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section title ────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppFonts.childHeading(
              textTheme.titleLarge?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: ChildPalette.text(brightness),
                height: 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: ChildPalette.textSoft(brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ── Badges ───────────────────────────────────────────────────────────────

/// Badges wrap onto new rows instead of scrolling sideways, and their names
/// get two lines so they are not cut (plan item 35).
class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.badges});

  final List<gam.Badge> badges;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // At least three badges per row on a phone, more when there is room.
        final perRow = (constraints.maxWidth / 112).floor().clamp(3, 6);
        const gap = 10.0;
        final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final badge in badges)
              SizedBox(width: width, child: _BadgeTile(badge: badge)),
          ],
        );
      },
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final gam.Badge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final earned = badge.isEarned;
    final name = l10n.badgeName(badge.nameKey);

    return Semantics(
      label: earned ? name : '$name, ${l10n.lockedLabel}',
      excludeSemantics: true,
      child: StickerCard(
        edgeColor: earned ? badge.color : null,
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: earned
                    ? badge.color.withValuesCompat(alpha: 0.2)
                    : ChildPalette.cardEdge(brightness)
                        .withValuesCompat(alpha: 0.6),
              ),
              child: earned
                  ? Text(badge.iconEmoji, style: const TextStyle(fontSize: 26))
                  : Icon(
                      Icons.lock_rounded,
                      size: 24,
                      color: ChildPalette.textSoft(brightness),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: earned
                        ? ChildPalette.text(brightness)
                        : ChildPalette.textSoft(brightness),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Achievements ─────────────────────────────────────────────────────────

/// One column on a phone, two when the page is wide enough.
class _AchievementGrid extends StatelessWidget {
  const _AchievementGrid({required this.achievements});

  final List<gam.Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 2 : 1;
        const gap = 12.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final achievement in achievements)
              SizedBox(
                width: width,
                child: _AchievementTile(achievement: achievement),
              ),
          ],
        );
      },
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement});

  final gam.Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final unlocked = achievement.isUnlocked;
    final unlockedAt = achievement.unlockedAt;

    return MergeSemantics(
      child: StickerCard(
        edgeColor: unlocked ? ChildPalette.sun.edge : null,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: unlocked
                    ? ChildPalette.sun.fill.withValuesCompat(alpha: 0.28)
                    : ChildPalette.cardEdge(brightness)
                        .withValuesCompat(alpha: 0.6),
              ),
              child: unlocked
                  ? Text(
                      achievement.iconEmoji,
                      style: const TextStyle(fontSize: 26),
                    )
                  : Icon(
                      Icons.lock_rounded,
                      size: 24,
                      semanticLabel: l10n.lockedLabel,
                      color: ChildPalette.textSoft(brightness),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.achievementTitle(achievement.titleKey),
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: ChildPalette.text(brightness),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.achievementDescription(achievement.descriptionKey),
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: ChildPalette.textSoft(brightness),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Reward and date share a line under the text, so the
                  // description keeps the full width.
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _XpPill(xp: achievement.xpReward, muted: !unlocked),
                      if (unlocked && unlockedAt != null)
                        Text(
                          l10n.gamificationUnlockedOn(
                            _formatDate(context, unlockedAt),
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            // Green was under 4.5:1 on the white card.
                            color: ChildPalette.textSoft(brightness),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "2 November 2026" / "2 نوفمبر 2026": the month in words, and the same
/// Western digits as every other number on the page (no weekday).
String _formatDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return (DateFormat('d MMMM y', locale)..useNativeDigits = false)
      .format(date);
}

class _XpPill extends StatelessWidget {
  const _XpPill({required this.xp, required this.muted});

  final int xp;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: muted
            ? ChildPalette.cardEdge(brightness).withValuesCompat(alpha: 0.6)
            : ChildPalette.sun.fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        l10n.gamificationXpReward(xp),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: muted ? ChildPalette.text(brightness) : ChildPalette.ink,
        ),
      ),
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────────────

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return StickerCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: ChildPalette.violet.fill, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ChildPalette.text(brightness),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
