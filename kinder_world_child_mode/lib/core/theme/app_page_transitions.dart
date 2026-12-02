import 'package:flutter/material.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';

/// One page transition for the whole app: the new page fades in while it
/// slides a short way forward, in the reading direction (from the left in
/// Arabic). Instant when the system asks to reduce motion.
class KwPageTransitionsBuilder extends PageTransitionsBuilder {
  const KwPageTransitionsBuilder();

  /// How far the incoming page travels, as a share of the page width.
  static const double travel = 0.06;

  @override
  Duration get transitionDuration => AppDurations.medium;

  @override
  Duration get reverseTransitionDuration => AppDurations.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl ? -1.0 : 1.0;
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppCurves.standard,
      reverseCurve: AppCurves.standard.flipped,
    );
    final behind = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppCurves.standard,
      reverseCurve: AppCurves.standard.flipped,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: Offset(-travel / 2 * forward, 0),
      ).animate(behind),
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(travel * forward, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

/// iOS and macOS keep the platform slide, which carries the swipe-back
/// gesture; everything else, the web included, uses [KwPageTransitionsBuilder].
const kwPageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: KwPageTransitionsBuilder(),
    TargetPlatform.fuchsia: KwPageTransitionsBuilder(),
    TargetPlatform.windows: KwPageTransitionsBuilder(),
    TargetPlatform.linux: KwPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
  },
);
