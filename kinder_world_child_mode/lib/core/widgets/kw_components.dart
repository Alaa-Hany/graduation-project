// Shared "Kinder World" building blocks used by the redesigned screens.
//
// Child mode uses the sticker look (solid bottom edge that presses down);
// parent and admin screens use [KwMaxWidth] and the plain Material theme.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/navigation/app_navigation_controller.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

/// Centers [child] and caps its width so wide screens don't stretch content.
class KwMaxWidth extends StatelessWidget {
  const KwMaxWidth({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Scales its child down slightly while pressed. Purely visual: the tap
/// callback is whatever the caller already had.
class KwPressable extends StatefulWidget {
  const KwPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
    this.semanticLabel,
    this.haptic = false,
    this.focusRadius = AppRadius.xxl,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final String? semanticLabel;
  final bool haptic;

  /// Corner radius of the keyboard focus ring; match the child's shape.
  final double focusRadius;

  @override
  State<KwPressable> createState() => _KwPressableState();
}

class _KwPressableState extends State<KwPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale =
        _pressed && !reduceMotionOf(context) ? widget.pressedScale : 1.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: _KeyboardActivatable(
        onActivate: widget.onTap,
        radius: widget.focusRadius,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: enabled
              ? () {
                  if (widget.haptic) HapticFeedback.selectionClick();
                  widget.onTap!();
                }
              : null,
          child: AnimatedScale(
            scale: scale,
            duration: AppDurations.press,
            curve: AppCurves.standard,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Lets a tappable card take keyboard focus (Tab) and fire on Enter or
/// Space, with a ring while focused, so it works without a mouse on the web
/// and with switch access. Does nothing when [onActivate] is null.
class _KeyboardActivatable extends StatefulWidget {
  const _KeyboardActivatable({
    required this.onActivate,
    required this.radius,
    required this.child,
  });

  final VoidCallback? onActivate;
  final double radius;
  final Widget child;

  @override
  State<_KeyboardActivatable> createState() => _KeyboardActivatableState();
}

class _KeyboardActivatableState extends State<_KeyboardActivatable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onActivate = widget.onActivate;
    if (onActivate == null) return widget.child;
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) {
        if (mounted && value != _focused) setState(() => _focused = value);
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onActivate();
            return null;
          },
        ),
        // On the web, Enter sends ButtonActivateIntent rather than
        // ActivateIntent.
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) {
            onActivate();
            return null;
          },
        ),
      },
      // Two-tone ring (dark outside, white inside) so it shows on light and
      // dark pages and on bright pictures. Drawn inside the card's bounds,
      // so a grid or list edge cannot clip it. The Stack is always there so
      // the card keeps its state when focus comes and goes. Passthrough keeps
      // the parent's constraints, so a card still fills its grid cell.
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_focused)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const ValueKey('kw-focus-ring'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.radius),
                    border: Border.all(color: ChildPalette.ink, width: 3),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          (widget.radius - 3).clamp(0, double.infinity),
                        ),
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A chunky card with a solid bottom edge. When [onTap] is set the face
/// slides down onto the edge while pressed, like a physical button.
class StickerCard extends StatefulWidget {
  const StickerCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.edgeColor,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadius.xxl,
    this.edgeHeight = 5,
    this.semanticLabel,
    this.clip = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Color? edgeColor;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double edgeHeight;
  final String? semanticLabel;
  final bool clip;

  @override
  State<StickerCard> createState() => _StickerCardState();
}

class _StickerCardState extends State<StickerCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final face = widget.color ?? ChildPalette.card(brightness);
    final edge = widget.edgeColor ?? ChildPalette.cardEdge(brightness);
    final enabled = widget.onTap != null;
    final drop = _pressed ? widget.edgeHeight : 0.0;
    final borderRadius = BorderRadius.circular(widget.radius);

    Widget faceWidget = AnimatedContainer(
      duration: AppDurations.press,
      curve: AppCurves.standard,
      transform: Matrix4.translationValues(0, drop, 0),
      decoration: BoxDecoration(color: face, borderRadius: borderRadius),
      clipBehavior: widget.clip ? Clip.antiAlias : Clip.none,
      padding: widget.padding,
      child: widget.child,
    );

    final card = DecoratedBox(
      decoration: BoxDecoration(color: edge, borderRadius: borderRadius),
      child: Padding(
        padding: EdgeInsets.only(bottom: widget.edgeHeight),
        child: faceWidget,
      ),
    );

    if (!enabled) return card;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: _KeyboardActivatable(
        onActivate: widget.onTap,
        radius: widget.radius,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap!();
          },
          child: card,
        ),
      ),
    );
  }
}

/// Pill button in the sticker style. At least 52px tall.
class StickerButton extends StatelessWidget {
  const StickerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.accent = ChildPalette.violet,
    this.icon,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChildAccent accent;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final scheme = Theme.of(context).colorScheme;
    final fill = enabled ? accent.fill : scheme.surfaceContainerHighest;
    final edge = enabled ? accent.edge : scheme.outlineVariant;
    final onFill = enabled ? accent.onFill : scheme.onSurfaceVariant;

    return StickerCard(
      onTap: enabled ? onPressed : null,
      color: fill,
      edgeColor: edge,
      radius: AppRadius.full,
      edgeHeight: 4,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.md,
      ),
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: onFill,
                ),
              )
            else ...[
              if (icon != null) ...[
                Icon(icon, color: onFill, size: 22),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: onFill,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sky gradient with sparkles, taken from the splash artwork. Light mode is
/// the pastel sky; dark mode is a night sky.
class ChildSkyBackground extends StatelessWidget {
  const ChildSkyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: ChildPalette.skyGradient(brightness),
        ),
      ),
      child: CustomPaint(
        painter: _SkySparklesPainter(
          color: Colors.white.withValuesCompat(
              alpha: brightness == Brightness.dark ? 0.55 : 0.9),
        ),
        child: child,
      ),
    );
  }
}

class _SkySparklesPainter extends CustomPainter {
  const _SkySparklesPainter({required this.color});

  final Color color;

  // x, y (fractions), radius.
  static const List<List<double>> _points = <List<double>>[
    [0.08, 0.06, 4.5],
    [0.90, 0.09, 4.0],
    [0.30, 0.14, 2.5],
    [0.68, 0.18, 3.0],
    [0.05, 0.36, 3.0],
    [0.95, 0.42, 3.5],
    [0.16, 0.62, 2.5],
    [0.86, 0.68, 3.0],
    [0.50, 0.04, 3.0],
    [0.40, 0.88, 2.5],
    [0.74, 0.92, 3.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final p in _points) {
      final center = Offset(size.width * p[0], size.height * p[1]);
      final r = p[2];
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final angle = i * math.pi / 4 - math.pi / 2;
        final radius = i.isEven ? r : r * 0.3;
        final point =
            center + Offset(radius * math.cos(angle), radius * math.sin(angle));
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SkySparklesPainter oldDelegate) =>
      oldDelegate.color != color;
}

enum KwMascotMotion { none, bounce, wave }

/// The two kids from the splash screen. Only one pose exists, so motion is
/// done in code: a soft bounce or a side-to-side wave. Static when the user
/// asked for reduced motion.
class KwMascot extends StatefulWidget {
  const KwMascot({
    super.key,
    this.height = 160,
    this.motion = KwMascotMotion.bounce,
    this.semanticLabel,
  });

  final double height;
  final KwMascotMotion motion;
  final String? semanticLabel;

  @override
  State<KwMascot> createState() => _KwMascotState();
}

class _KwMascotState extends State<KwMascot>
    with SingleTickerProviderStateMixin {
  // The greeting plays a few times and then rests: motion that never stops
  // is distracting, and it must not run past five seconds unprompted.
  static const int _cycles = 3;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..addStatusListener(_onStatus);
  int _cyclesLeft = 0;
  bool _started = false;

  void _onStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed) {
      _controller.reverse();
    } else if (status == AnimationStatus.dismissed && _cyclesLeft > 0) {
      _cyclesLeft--;
      _controller.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        widget.motion != KwMascotMotion.none && !reduceMotionOf(context);
    if (animate && !_started) {
      _started = true;
      _cyclesLeft = _cycles - 1;
      _controller.forward();
    } else if (!animate) {
      _cyclesLeft = 0;
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The artwork is 1024x1536 with transparent margins; the kids occupy
    // x 50..950 and y 190..1276. Crop to that box (plus a few pixels) so
    // [KwMascot.height] is the height of the kids, not of the empty canvas.
    const visibleWidth = 0.898;
    const visibleHeight = 0.72;
    final fullHeight = widget.height / visibleHeight;
    final image = ClipRect(
      child: Align(
        alignment: const Alignment(-0.235, -0.163),
        widthFactor: visibleWidth,
        heightFactor: visibleHeight,
        child: _buildArtwork(fullHeight),
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      child: image,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        switch (widget.motion) {
          case KwMascotMotion.none:
            return child!;
          case KwMascotMotion.bounce:
            return Transform.translate(
              offset: Offset(0, -widget.height * 0.035 * t),
              child: child,
            );
          case KwMascotMotion.wave:
            return Transform.rotate(
              angle: (t - 0.5) * 0.09,
              alignment: Alignment.bottomCenter,
              child: child,
            );
        }
      },
    );
  }

  Widget _buildArtwork(double fullHeight) {
    return Image.asset(
      AppBrandAssets.mascot,
      height: fullHeight,
      width: fullHeight * 1024 / 1536,
      fit: BoxFit.contain,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.semanticLabel == null,
      // Decode near display size; the source is far larger than needed.
      cacheHeight: (fullHeight * 2).round(),
    );
  }
}

/// Shows the "you did it" dialog: confetti, the mascot, a title and the
/// points earned. Resolves when the child taps the button.
Future<void> showKwCelebration(
  BuildContext context, {
  required String title,
  required String buttonLabel,
  String? message,
  String? rewardLabel,
}) {
  HapticFeedback.mediumImpact();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: Colors.black.withValuesCompat(alpha: 0.55),
    transitionDuration: AppDurations.medium,
    pageBuilder: (context, _, __) => _CelebrationDialog(
      title: title,
      message: message,
      rewardLabel: rewardLabel,
      buttonLabel: buttonLabel,
    ),
    transitionBuilder: (context, animation, _, child) {
      if (reduceMotionOf(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: AppCurves.bounce),
          child: child,
        ),
      );
    },
  );
}

class _CelebrationDialog extends StatefulWidget {
  const _CelebrationDialog({
    required this.title,
    required this.buttonLabel,
    this.message,
    this.rewardLabel,
  });

  final String title;
  final String buttonLabel;
  final String? message;
  final String? rewardLabel;

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: AppDurations.celebration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (!reduceMotionOf(context)) _confetti.forward();
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;
    final textColor = ChildPalette.text(brightness);

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _confetti,
              builder: (context, _) => CustomPaint(
                painter: _ConfettiPainter(progress: _confetti.value),
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Material(
                type: MaterialType.transparency,
                child: StickerCard(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const KwMascot(height: 150),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: textColor,
                        ),
                      ),
                      if (widget.message != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          widget.message!,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: ChildPalette.textSoft(brightness),
                          ),
                        ),
                      ],
                      if (widget.rewardLabel != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: ChildPalette.sun.fill,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: ChildPalette.sun.onFill,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  widget.rewardLabel!,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: ChildPalette.sun.onFill,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      StickerButton(
                        label: widget.buttonLabel,
                        accent: ChildPalette.leaf,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});

  final double progress;

  static const int _count = 70;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final random = math.Random(7);
    final fade = progress > 0.75 ? (1 - progress) / 0.25 : 1.0;
    for (var i = 0; i < _count; i++) {
      final startX = random.nextDouble() * size.width;
      final drift = (random.nextDouble() - 0.5) * size.width * 0.3;
      final speed = 0.7 + random.nextDouble() * 0.8;
      final delay = random.nextDouble() * 0.25;
      final spin = random.nextDouble() * math.pi * 2;
      final w = 6 + random.nextDouble() * 6;
      final accent = ChildPalette.accents[i % ChildPalette.accents.length];

      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final x = startX + drift * t;
      final y = -20 + (size.height + 40) * t * speed;
      if (y > size.height + 20) continue;

      canvas
        ..save()
        ..translate(x, y)
        ..rotate(spin + t * 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: w * 0.55),
          const Radius.circular(2),
        ),
        Paint()..color = accent.fill.withValuesCompat(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Quiet top row for parent/admin sign-in pages: a 48px back button and a
/// small badge saying which door this is. Replaces the tall gradient headers
/// that kept a quarter of the screen while the form scrolled underneath.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    required this.onBack,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onBack;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const BackButtonIcon(),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        ),
        const Spacer(),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: scheme.onPrimaryContainer),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Top row of an inner child-mode page: one round back button and the page
/// name, the same shape and colour on every page.
class ChildPageHeader extends StatelessWidget {
  const ChildPageHeader({super.key, required this.title, this.trailing});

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
            onPressed: () => _back(context),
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

  /// Closes the page when one was opened on top of another. A routed page
  /// reached by URL or refresh (`/child/achievements`, `/child/store`) has
  /// nothing under it, so the app's back handler takes the child to the
  /// page's parent route instead of the arrow doing nothing.
  static void _back(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop() || GoRouter.maybeOf(context) == null) {
      navigator.maybePop();
      return;
    }
    context.appBack();
  }
}

/// A child-mode page: the sky background, the safe area and a capped content
/// width. Every child screen uses it so they all share one frame.
class ChildSkyPage extends StatelessWidget {
  const ChildSkyPage({super.key, required this.body});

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
