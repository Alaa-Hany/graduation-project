import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/progress_record.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/providers/progress_controller.dart';
import 'package:kinder_world/core/services/gamification_service.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';
import 'package:kinder_world/core/widgets/child_safe_ui.dart';
import 'package:kinder_world/core/widgets/kw_components.dart';
import 'package:kinder_world/features/child_mode/learn/lesson_content_provider.dart';
import 'package:kinder_world/router.dart';

/// A lesson in five steps (intro, content, practice, quiz, result) on the
/// sky background, with a close button and a progress bar on top.
class LessonFlowScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const LessonFlowScreen({
    super.key,
    required this.lessonId,
  });

  @override
  ConsumerState<LessonFlowScreen> createState() => _LessonFlowScreenState();
}

class _LessonFlowScreenState extends ConsumerState<LessonFlowScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  bool _isCompleting = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // Step 1 of 5 on open (it used to fill the whole bar first).
    _controller.animateTo(1 / 5);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 4) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentStep++;
      });
      _controller.animateTo(
        (_currentStep + 1) / 5,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return;
    }
    _completeLesson();
  }

  Future<void> _completeLesson() async {
    if (_isCompleting) return;
    final childProfile = ref.read(currentChildProvider);
    if (childProfile == null) return;
    final lesson =
        await ref.read(lessonContentProvider(widget.lessonId).future);

    setState(() {
      _isCompleting = true;
    });

    await ref
        .read(progressControllerProvider.notifier)
        .recordActivityCompletion(
          childId: childProfile.id,
          activityId: 'lesson_${widget.lessonId}',
          score: 100,
          duration: lesson.durationMinutes,
          xpEarned: lesson.xpReward,
          notes: lesson.title,
          completionStatus: CompletionStatus.completed,
          moodAfter: childProfile.currentMood,
        );

    await ref.read(gamificationStateProvider.notifier).recordActivity(
          childId: childProfile.id,
          type: ActivityType.lesson,
          category: lesson.category,
          score: 100,
          awardXp: false, // XP added by recordActivityCompletion above
          activityId: 'lesson_${widget.lessonId}',
        );
    unawaited(HapticFeedback.lightImpact());

    if (mounted) {
      showXpGainPopup(context, xp: lesson.xpReward);
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }

    if (mounted) {
      context.go('/child/home');
    }
  }

  void _close() => context.appBack(fallback: Routes.childLearn);

  @override
  Widget build(BuildContext context) {
    final lessonAsync = ref.watch(lessonContentProvider(widget.lessonId));
    final brightness = Theme.of(context).brightness;

    return ChildSkyPage(
      body: lessonAsync.when(
        loading: () => Column(
          children: [
            _TopBar(onClose: _close),
            const Expanded(child: Center(child: CircularProgressIndicator())),
          ],
        ),
        error: (error, _) => Column(
          children: [
            _TopBar(onClose: _close),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ChildPalette.text(brightness),
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
        data: (lesson) => Column(
          children: [
            _TopBar(
              onClose: _close,
              // The controller already eases between steps, so the bar shows
              // exactly step / 5.
              progress: _controller,
              step: _currentStep + 1,
            ),
            Expanded(child: _buildCurrentStep(context, lesson)),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context, LearnLessonContent lesson) {
    switch (_currentStep) {
      case 0:
        return _buildIntroductionStep(context, lesson);
      case 1:
        return _buildContentStep(context, lesson);
      case 2:
        return _buildInteractiveStep(context, lesson);
      case 3:
        return _buildQuizStep(context);
      case 4:
        return _buildResultsStep(context, lesson);
      default:
        return const SizedBox();
    }
  }

  Widget _buildIntroductionStep(
    BuildContext context,
    LearnLessonContent lesson,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return _StepScroll(
      button: StickerButton(
        label: l10n.startLearning,
        icon: Icons.play_arrow_rounded,
        accent: ChildPalette.leaf,
        onPressed: _nextStep,
      ),
      children: [
        const SizedBox(height: 8),
        const Center(
          child: _BigBadge(
            icon: Icons.school_rounded,
            accent: ChildPalette.violet,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          lesson.title,
          textAlign: TextAlign.center,
          style: AppFonts.childHeading(
            textTheme.headlineMedium?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: ChildPalette.text(brightness),
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          lesson.description,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: ChildPalette.textSoft(brightness),
          ),
        ),
        const SizedBox(height: 24),
        _StatRow(
          tiles: [
            _StatData(
              icon: Icons.schedule_rounded,
              accent: ChildPalette.teal,
              value: l10n.minutesShort(lesson.durationMinutes),
              label: l10n.lessonTime,
            ),
            _StatData(
              icon: Icons.star_rounded,
              accent: ChildPalette.sun,
              value: '${lesson.xpReward}',
              label: l10n.xpReward,
            ),
            _StatData(
              icon: Icons.trending_up_rounded,
              accent: ChildPalette.pink,
              value: _difficultyLabel(l10n, lesson.difficulty),
              label: l10n.difficulty,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContentStep(
    BuildContext context,
    LearnLessonContent lesson,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return _StepScroll(
      button: _nextButton(l10n),
      children: [
        _StepTitle(text: l10n.learningContent),
        const SizedBox(height: 16),
        StickerCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.todayWeWillLearn,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ChildPalette.text(brightness),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                lesson.content,
                style: textTheme.titleMedium?.copyWith(
                  height: 1.6,
                  color: ChildPalette.text(brightness),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveStep(
    BuildContext context,
    LearnLessonContent lesson,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    const accent = ChildPalette.pink;

    return _StepScroll(
      button: _nextButton(l10n),
      children: [
        _StepTitle(text: l10n.letsPractice),
        const SizedBox(height: 16),
        StickerCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.interactiveActivity,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ChildPalette.text(brightness),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: accent.fill.withValuesCompat(
                    alpha: brightness == Brightness.dark ? 0.28 : 0.18,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.edge, width: 2),
                ),
                child: Text(
                  '\u{1F3AF}\n${l10n.tapCorrectAnswer}',
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ChildPalette.text(brightness),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuizStep(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return _StepScroll(
      button: _nextButton(l10n),
      children: [
        _StepTitle(text: l10n.quickQuiz),
        const SizedBox(height: 16),
        StickerCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.questionOf(1, 3),
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ChildPalette.textSoft(brightness),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.whatDidYouLearn,
                style: AppFonts.childHeading(
                  textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ChildPalette.text(brightness),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _AnswerOption(
                text: l10n.lessonAnswerOptionA,
                isSelected: false,
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _AnswerOption(
                text: l10n.lessonAnswerOptionB,
                isSelected: true,
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _AnswerOption(
                text: l10n.lessonAnswerOptionC,
                isSelected: false,
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsStep(
    BuildContext context,
    LearnLessonContent lesson,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return _StepScroll(
      button: StickerButton(
        label: l10n.continueText,
        icon: Icons.arrow_forward_rounded,
        accent: ChildPalette.leaf,
        loading: _isCompleting,
        onPressed: _completeLesson,
      ),
      children: [
        const SizedBox(height: 8),
        const Center(child: KwMascot(height: 150)),
        const SizedBox(height: 16),
        Text(
          l10n.greatJob,
          textAlign: TextAlign.center,
          style: AppFonts.childHeading(
            textTheme.headlineMedium?.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: ChildPalette.text(brightness),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.youCompletedLesson,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: ChildPalette.textSoft(brightness),
          ),
        ),
        const SizedBox(height: 24),
        _StatRow(
          tiles: [
            _StatData(
              icon: Icons.check_circle_rounded,
              accent: ChildPalette.leaf,
              value: '3/3',
              label: l10n.correct,
              ltrValue: true,
            ),
            _StatData(
              icon: Icons.star_rounded,
              accent: ChildPalette.sun,
              value: '${lesson.xpReward}',
              label: l10n.xpEarned,
            ),
            _StatData(
              icon: Icons.local_fire_department_rounded,
              accent: ChildPalette.pink,
              value: '5 ${l10n.daysLabel}',
              label: l10n.streak,
            ),
          ],
        ),
      ],
    );
  }

  Widget _nextButton(AppLocalizations l10n) => StickerButton(
        label: l10n.next,
        icon: Icons.arrow_forward_rounded,
        onPressed: _nextStep,
      );
}

String _difficultyLabel(AppLocalizations l10n, String difficulty) {
  switch (difficulty) {
    case 'beginner':
      return l10n.beginner;
    case 'intermediate':
      return l10n.intermediate;
    case 'advanced':
      return l10n.advanced;
    default:
      return difficulty;
  }
}

// ── Frame pieces ─────────────────────────────────────────────────────────

/// Close button, lesson progress bar and "step / 5".
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose, this.progress, this.step});

  final VoidCallback onClose;
  final Animation<double>? progress;
  final int? step;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final track = brightness == Brightness.dark
        ? const Color(0xFF3A4378)
        : const Color(0xFFFFFFFF);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Material(
            color: ChildPalette.card(brightness),
            shape: const CircleBorder(),
            elevation: 1,
            child: IconButton(
              icon: const Icon(Icons.close_rounded),
              color: ChildPalette.text(brightness),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(width: 14),
            Expanded(
              child: AnimatedBuilder(
                animation: progress!,
                builder: (context, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress!.value,
                    minHeight: 14,
                    backgroundColor: track,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      ChildPalette.leaf.fill,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '$step / 5',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: ChildPalette.text(brightness),
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A step's content that scrolls, with its main button under it.
class _StepScroll extends StatelessWidget {
  const _StepScroll({required this.children, required this.button});

  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        ...children,
        const SizedBox(height: 28),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: button,
          ),
        ),
      ],
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Semantics(
      header: true,
      child: Text(
        text,
        style: AppFonts.childHeading(
          Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: ChildPalette.text(brightness),
              ),
        ),
      ),
    );
  }
}

class _BigBadge extends StatelessWidget {
  const _BigBadge({required this.icon, required this.accent});

  final IconData icon;
  final ChildAccent accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: accent.fill,
        shape: BoxShape.circle,
        border: Border.all(color: accent.edge, width: 4),
      ),
      child: Icon(icon, size: 60, color: accent.onFill),
    );
  }
}

class _StatData {
  const _StatData({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
    this.ltrValue = false,
  });

  final IconData icon;
  final ChildAccent accent;
  final String value;
  final String label;

  /// Counts like "3/3" keep their order in Arabic.
  final bool ltrValue;
}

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
                        child: Directionality(
                          textDirection: tiles[i].ltrValue
                              ? TextDirection.ltr
                              : Directionality.of(context),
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

class _AnswerOption extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnswerOption({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    const accent = ChildPalette.violet;
    return StickerCard(
      onTap: onTap,
      semanticLabel: text,
      color: isSelected
          ? accent.fill
          : (brightness == Brightness.dark
              ? const Color(0xFF2C3470)
              : const Color(0xFFF2F4FF)),
      edgeColor: isSelected ? accent.edge : ChildPalette.cardEdge(brightness),
      edgeHeight: 4,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isSelected ? accent.onFill : ChildPalette.card(brightness),
                border: Border.all(
                  color: isSelected
                      ? accent.onFill
                      : ChildPalette.textSoft(brightness),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check_rounded, size: 18, color: accent.fill)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? accent.onFill
                          : ChildPalette.text(brightness),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
