import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/progress_record.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/child_safe_ui.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/data/lesson_catalog.dart';
import 'package:kinder_world/router.dart';

/// A subject's lesson path on the sky background: subject banner with the
/// path progress, the next lesson to start, then every lesson in order.
class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({
    super.key,
    required this.subject,
  });

  final String subject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final name = _getSubjectDisplayName(l10n, subject);
    final pathAsync = ref.watch(_subjectPathProvider(subject));

    return ChildSkyPage(
      body: pathAsync.when(
        loading: () => _Frame(
          title: name,
          child: const Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => _Frame(
          title: name,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ChildPalette.text(brightness),
                ),
              ),
            ),
          ),
        ),
        data: (path) {
          final lessons = path.lessons;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              ChildPageHeader(title: name),
              const SizedBox(height: 20),
              _SubjectBanner(
                name: name,
                icon: _getSubjectIcon(subject),
                accent: _subjectAccent(subject),
                lessonCount: lessons.length,
                completed: path.completedLessons,
                total: path.totalLessons,
              ),
              if (lessons.isEmpty)
                _EmptyLessons(message: l10n.noLessonsFound)
              else ...[
                if (path.nextLesson != null) ...[
                  const SizedBox(height: 14),
                  _NextLessonCard(
                    lesson: path.nextLesson!,
                    onStart: () => context.go(
                      '${Routes.childLearn}/lesson/${path.nextLesson!.id}',
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.availableLessons,
                    style: AppFonts.childHeading(
                      textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ChildPalette.text(brightness),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final (index, lesson) in lessons.indexed) ...[
                  if (index > 0) const SizedBox(height: 12),
                  _LessonCard(
                    lesson: lesson,
                    levelNumber: index + 1,
                    onTap: () {
                      if (!lesson.isUnlocked) {
                        HapticFeedback.selectionClick();
                        final requirements = lesson.missingPrerequisites.isEmpty
                            ? l10n.finishPreviousLevel
                            : l10n.lessonNeedsFirst(
                                lesson.missingPrerequisites.first,
                              );
                        showChildFeedbackSnackBar(
                          context,
                          requirements,
                          success: false,
                        );
                        return;
                      }
                      HapticFeedback.lightImpact();
                      context.go('${Routes.childLearn}/lesson/${lesson.id}');
                    },
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  ChildAccent _subjectAccent(String value) {
    switch (value) {
      case 'math':
        return ChildPalette.violet;
      case 'science':
        return ChildPalette.leaf;
      case 'reading':
        return ChildPalette.pink;
      case 'history':
        return ChildPalette.sun;
      default:
        return ChildPalette.teal;
    }
  }

  IconData _getSubjectIcon(String value) {
    switch (value) {
      case 'math':
        return Icons.calculate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'reading':
        return Icons.menu_book_rounded;
      case 'history':
        return Icons.history_edu_rounded;
      case 'geography':
        return Icons.public_rounded;
      default:
        return Icons.school_rounded;
    }
  }

  String _getSubjectDisplayName(AppLocalizations l10n, String value) {
    switch (value) {
      case 'math':
        return l10n.mathematics;
      case 'science':
        return l10n.science;
      case 'reading':
        return l10n.reading;
      case 'history':
        return l10n.history;
      case 'geography':
        return l10n.geography;
      default:
        return value;
    }
  }
}

final _subjectPathProvider =
    FutureProvider.autoDispose.family<_SubjectPathData, String>(
  (ref, subject) async {
    final childId = ref.watch(currentChildIdProvider);
    final repo = ref.watch(progressRepositoryProvider);
    final completedActivityIds = <String>{};

    if (childId != null && childId.isNotEmpty) {
      final records = await repo.getProgressForChild(childId);
      for (final record in records) {
        if (record.completionStatus != CompletionStatus.completed) continue;
        completedActivityIds.add(record.activityId);
      }
    }

    final blueprints = lessonsForSubject(subject);
    final completedLessonIds = completedActivityIds
        .where((id) => id.startsWith('lesson_'))
        .map((id) => id.replaceFirst('lesson_', ''))
        .toSet();

    final byId = {for (final lesson in blueprints) lesson.id: lesson};
    final lessons = blueprints.map((lesson) {
      final completed = completedLessonIds.contains(lesson.id);
      final missingPrerequisites = lesson.prerequisites
          .where((id) => !completedLessonIds.contains(id))
          .map((id) => byId[id]?.title ?? id)
          .toList(growable: false);
      final unlocked = completed || missingPrerequisites.isEmpty;
      return _LessonProgress(
        id: lesson.id,
        title: lesson.title,
        description: lesson.description,
        durationMinutes: lesson.durationMinutes,
        difficulty: _difficultyFromString(lesson.difficulty),
        xpReward: lesson.xpReward,
        prerequisites: lesson.prerequisites,
        missingPrerequisites: missingPrerequisites,
        isCompleted: completed,
        isUnlocked: unlocked,
      );
    }).toList(growable: false);

    _LessonProgress? nextLesson;
    for (final lesson in lessons) {
      if (!lesson.isCompleted && lesson.isUnlocked) {
        nextLesson = lesson;
        break;
      }
    }

    final completedCount = lessons.where((lesson) => lesson.isCompleted).length;

    return _SubjectPathData(
      lessons: lessons,
      nextLesson: nextLesson,
      completedLessons: completedCount,
      totalLessons: lessons.length,
    );
  },
);

// ── Frame for loading and error ──────────────────────────────────────────

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: ChildPageHeader(title: title),
        ),
        Expanded(child: child),
      ],
    );
  }
}

// ── Subject banner ───────────────────────────────────────────────────────

class _SubjectBanner extends StatelessWidget {
  const _SubjectBanner({
    required this.name,
    required this.icon,
    required this.accent,
    required this.lessonCount,
    required this.completed,
    required this.total,
  });

  final String name;
  final IconData icon;
  final ChildAccent accent;
  final int lessonCount;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final ink = accent.onFill;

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
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: ink.withValuesCompat(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: ink),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppFonts.childHeading(
                          textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: ink,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.availableLessons}: $lessonCount',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.levelsSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : completed / total,
                minHeight: 12,
                backgroundColor: ink.withValuesCompat(alpha: 0.22),
                valueColor: AlwaysStoppedAnimation<Color>(ink),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${l10n.lessonsCompletedLabel}: ',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                // Counts stay "1 / 3" in Arabic too.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '$completed / $total',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLessons extends StatelessWidget {
  const _EmptyLessons({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const KwMascot(height: 120),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppFonts.childHeading(
              Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ChildPalette.text(brightness),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Lessons ──────────────────────────────────────────────────────────────

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.lesson,
    required this.onStart,
  });

  final _LessonProgress lesson;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return StickerCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RoundIcon(
                icon: Icons.flag_rounded,
                accent: ChildPalette.violet,
                brightness: brightness,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.continueLearning,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ChildPalette.textSoft(brightness),
                      ),
                    ),
                    Text(
                      lesson.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: ChildPalette.text(brightness),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _LessonPills(lesson: lesson),
          const SizedBox(height: 14),
          StickerButton(
            label: l10n.start,
            icon: Icons.play_arrow_rounded,
            accent: ChildPalette.leaf,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.levelNumber,
    required this.onTap,
  });

  final _LessonProgress lesson;
  final int levelNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final locked = !lesson.isUnlocked;
    final completed = lesson.isCompleted;
    final status = completed
        ? l10n.complete
        : (locked ? l10n.lockedLabel : l10n.unlockedLabel);
    final statusAccent =
        completed ? ChildPalette.leaf : (locked ? null : ChildPalette.violet);

    return StickerCard(
      onTap: onTap,
      semanticLabel: '${lesson.title}. $status',
      padding: const EdgeInsets.all(16),
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepBadge(
              number: levelNumber,
              accent: statusAccent,
              brightness: brightness,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: locked
                          ? ChildPalette.textSoft(brightness)
                          : ChildPalette.text(brightness),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lesson.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: ChildPalette.textSoft(brightness),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _LessonPills(lesson: lesson),
                  if (lesson.missingPrerequisites.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.lessonNeedsFirst(
                        lesson.missingPrerequisites.join('، '),
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ChildPalette.textSoft(brightness),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              completed
                  ? Icons.check_circle_rounded
                  : locked
                      ? Icons.lock_rounded
                      : Icons.play_circle_fill_rounded,
              size: 30,
              color: completed
                  ? ChildPalette.leaf.edge
                  : locked
                      ? ChildPalette.textSoft(brightness)
                      : _accentOn(ChildPalette.violet, brightness),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonPills extends StatelessWidget {
  const _LessonPills({required this.lesson});

  final _LessonProgress lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _MiniPill(
          icon: Icons.schedule_rounded,
          label: l10n.minutesShort(lesson.durationMinutes),
          accent: ChildPalette.teal,
        ),
        _MiniPill(
          icon: Icons.star_rounded,
          label: l10n.gamificationXpReward(lesson.xpReward),
          accent: ChildPalette.sun,
        ),
        _MiniPill(
          icon: Icons.trending_up_rounded,
          label: _difficultyLabel(l10n, lesson.difficulty),
          accent: _difficultyAccent(lesson.difficulty),
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.number,
    required this.accent,
    required this.brightness,
  });

  final int number;

  /// Null for a locked lesson.
  final ChildAccent? accent;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final fill = accent?.fill ?? ChildPalette.cardEdge(brightness);
    final ink = accent?.onFill ?? ChildPalette.text(brightness);
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: accent?.edge ?? ChildPalette.textSoft(brightness),
          width: 2,
        ),
      ),
      child: Text(
        '$number',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: ink,
            ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.accent,
    required this.brightness,
  });

  final IconData icon;
  final ChildAccent accent;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: accent.fill.withValuesCompat(alpha: 0.22),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: _accentOn(accent, brightness)),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final ChildAccent accent;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent.fill.withValuesCompat(
          alpha: brightness == Brightness.dark ? 0.28 : 0.18,
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _accentOn(accent, brightness)),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ChildPalette.text(brightness),
                ),
          ),
        ],
      ),
    );
  }
}

/// The accent's edge on a light card, its fill on a dark one, so icons stay
/// readable in both themes.
Color _accentOn(ChildAccent accent, Brightness brightness) =>
    brightness == Brightness.dark ? accent.fill : accent.edge;

ChildAccent _difficultyAccent(_Difficulty difficulty) {
  switch (difficulty) {
    case _Difficulty.beginner:
      return ChildPalette.leaf;
    case _Difficulty.intermediate:
      return ChildPalette.sun;
    case _Difficulty.advanced:
      return ChildPalette.pink;
  }
}

String _difficultyLabel(AppLocalizations l10n, _Difficulty difficulty) {
  switch (difficulty) {
    case _Difficulty.beginner:
      return l10n.beginner;
    case _Difficulty.intermediate:
      return l10n.intermediate;
    case _Difficulty.advanced:
      return l10n.advanced;
  }
}

_Difficulty _difficultyFromString(String difficulty) {
  switch (difficulty) {
    case 'beginner':
      return _Difficulty.beginner;
    case 'advanced':
      return _Difficulty.advanced;
    default:
      return _Difficulty.intermediate;
  }
}

enum _Difficulty { beginner, intermediate, advanced }

class _LessonProgress {
  const _LessonProgress({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.difficulty,
    required this.xpReward,
    required this.prerequisites,
    required this.missingPrerequisites,
    required this.isCompleted,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final int durationMinutes;
  final _Difficulty difficulty;
  final int xpReward;
  final List<String> prerequisites;
  final List<String> missingPrerequisites;
  final bool isCompleted;
  final bool isUnlocked;
}

class _SubjectPathData {
  const _SubjectPathData({
    required this.lessons,
    required this.nextLesson,
    required this.completedLessons,
    required this.totalLessons,
  });

  final List<_LessonProgress> lessons;
  final _LessonProgress? nextLesson;
  final int completedLessons;
  final int totalLessons;
}
