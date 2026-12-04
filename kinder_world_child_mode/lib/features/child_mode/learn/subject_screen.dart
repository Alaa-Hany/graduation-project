import 'dart:math' as math;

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
                    l10n.learningMapTitle,
                    style: AppFonts.childHeading(
                      textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ChildPalette.text(brightness),
                      ),
                    ),
                  ),
                ),
                Text(
                  l10n.learningMapSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ChildPalette.textSoft(brightness),
                  ),
                ),
                const SizedBox(height: 16),
                // The lessons as stops on a winding road: done, the one to
                // do now (with the mascot), and locked ones. Unlocking is the
                // same as before: a lesson opens once the ones it needs are
                // done.
                _LessonMap(
                  lessons: lessons,
                  currentId: path.nextLesson?.id,
                  onTap: (lesson) {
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

/// The lesson path drawn as a road with a stop per lesson, zig-zagging down
/// the page. Stops start on the reading side (right in Arabic).
class _LessonMap extends StatelessWidget {
  const _LessonMap({
    required this.lessons,
    required this.currentId,
    required this.onTap,
  });

  final List<_LessonProgress> lessons;
  final String? currentId;
  final ValueChanged<_LessonProgress> onTap;

  /// Where each stop sits across the road, as a share of the width.
  static const _lanes = <double>[0.5, 0.78, 0.5, 0.22];
  static const _rowHeight = 168.0;
  static const _stopSize = 76.0;
  static const _labelWidth = 150.0;
  static const _maxWidth = 460.0;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, _maxWidth);
        Offset centre(int index) {
          var share = _lanes[index % _lanes.length];
          if (rtl) share = 1 - share;
          // Keep the stop and its label inside the road's width.
          final x = (width * share)
              .clamp(_labelWidth / 2,
                  math.max(_labelWidth / 2, width - _labelWidth / 2))
              .toDouble();
          return Offset(x, _stopSize / 2 + 8 + index * _rowHeight);
        }

        final points = [for (var i = 0; i < lessons.length; i++) centre(i)];
        final height = (lessons.length - 1) * _rowHeight + _stopSize + 92;
        final currentIndex = lessons.indexWhere((l) => l.id == currentId);

        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RoadPainter(
                      points: points,
                      // A stretch of road is lit once the stop it leads to
                      // is open.
                      lit: [
                        for (var i = 1; i < lessons.length; i++)
                          lessons[i].isUnlocked,
                      ],
                      // The card edge is near-black at night, so the road
                      // there is a soft ink that still shows on the sky.
                      road: brightness == Brightness.dark
                          ? ChildPalette.inkSoft
                          : ChildPalette.cardEdge(brightness),
                      litRoad: ChildPalette.leaf.fill,
                    ),
                  ),
                ),
                for (final (index, lesson) in lessons.indexed)
                  Positioned(
                    left: points[index].dx - _labelWidth / 2,
                    top: points[index].dy - _stopSize / 2,
                    width: _labelWidth,
                    child: _MapStop(
                      lesson: lesson,
                      number: index + 1,
                      isCurrent: index == currentIndex,
                      size: _stopSize,
                      onTap: () => onTap(lesson),
                    ),
                  ),
                if (currentIndex >= 0)
                  Positioned(
                    // Beside the current stop, on the side with more room.
                    left: points[currentIndex].dx < width / 2
                        ? points[currentIndex].dx + _stopSize / 2 + 6
                        : points[currentIndex].dx - _stopSize / 2 - 6 - 66,
                    top: points[currentIndex].dy - _stopSize / 2 - 6,
                    child: const ExcludeSemantics(
                      child: KwMascot(height: 76),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MapStop extends StatelessWidget {
  const _MapStop({
    required this.lesson,
    required this.number,
    required this.isCurrent,
    required this.size,
    required this.onTap,
  });

  final _LessonProgress lesson;
  final int number;
  final bool isCurrent;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final locked = !lesson.isUnlocked;
    final done = lesson.isCompleted;
    final accent = done
        ? ChildPalette.leaf
        : locked
            ? null
            : ChildPalette.violet;
    final fill = accent?.fill ?? ChildPalette.card(brightness);
    final edge = accent?.edge ?? ChildPalette.cardEdge(brightness);
    final ink = accent?.onFill ?? ChildPalette.textSoft(brightness);
    final status =
        done ? l10n.complete : (locked ? l10n.lockedLabel : l10n.unlockedLabel);

    return Semantics(
      button: true,
      label: '$number. ${lesson.title}. $status',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                    // The lesson to do now wears a sun ring.
                    border: Border.all(
                      color: isCurrent ? ChildPalette.sun.fill : edge,
                      width: isCurrent ? 5 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(color: edge, offset: const Offset(0, 5)),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: done
                      ? Icon(Icons.check_rounded, size: 40, color: ink)
                      : locked
                          ? Icon(Icons.lock_rounded, size: 30, color: ink)
                          : Text(
                              '$number',
                              style: AppFonts.childHeading(
                                textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                ),
                              ),
                            ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              lesson.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: locked
                    ? ChildPalette.textSoft(brightness)
                    : ChildPalette.text(brightness),
              ),
            ),
            if (done)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(Icons.star_rounded,
                        size: 18, color: ChildPalette.sun.fill),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The road between the stops: a thick rounded line through every stop,
/// green where the child has already reached.
class _RoadPainter extends CustomPainter {
  _RoadPainter({
    required this.points,
    required this.lit,
    required this.road,
    required this.litRoad,
  });

  final List<Offset> points;

  /// One entry per stretch: true when the stop it leads to is open.
  final List<bool> lit;
  final Color road;
  final Color litRoad;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];
      final midY = (from.dy + to.dy) / 2;
      final stretch = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(from.dx, midY, to.dx, midY, to.dx, to.dy);
      canvas.drawPath(
        stretch,
        Paint()
          ..color = lit[i - 1] ? litRoad : road
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.points != points ||
      old.lit != lit ||
      old.road != road ||
      old.litRoad != litRoad;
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
