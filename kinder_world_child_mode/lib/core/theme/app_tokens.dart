import 'package:flutter/material.dart';

/// Design tokens shared by every screen.
///
/// Colors live in [ThemePalette] / the theme extensions; this file holds the
/// non-color scales (spacing, radius, motion, layout widths) plus the fixed
/// "sticker book" palette used by child mode, which is taken from the app
/// logo and the splash artwork.
class AppDurations {
  AppDurations._();

  static const Duration press = Duration(milliseconds: 110);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration celebration = Duration(milliseconds: 2400);
}

class AppCurves {
  AppCurves._();

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve bounce = Curves.easeOutBack;
}

/// Font families. Cairo is the app font (set in the theme); the display
/// face is for child-mode headings only.
class AppFonts {
  AppFonts._();

  /// Rounded, friendly, covers Arabic and Latin. Registered in pubspec with
  /// weights 700 and 800; heavier requests resolve to 800.
  static const String childDisplay = 'Baloo Bhaijaan 2';

  /// Glyphs the display face lacks fall back to the app fonts.
  static const List<String> childDisplayFallback = <String>['Cairo', 'Poppins'];

  /// Turns a text style into a child-mode heading. Baloo sits lower and
  /// looser than Cairo, so tight tracking and line height are reset.
  static TextStyle childHeading(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFamily: childDisplay,
      fontFamilyFallback: childDisplayFallback,
      letterSpacing: 0,
    );
  }
}

/// Content width limits so wide screens don't stretch forms and lists.
class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  /// Forms: login, register, dialogs.
  static const double formMaxWidth = 480;

  /// Reading / single-column content.
  static const double contentMaxWidth = 720;

  /// Dashboards with multi-column grids.
  static const double dashboardMaxWidth = 1120;
}

/// True when the user (or the OS) asked for less motion. Every looping or
/// decorative animation must check this and render its resting state instead.
bool reduceMotionOf(BuildContext context) {
  return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

/// Looping decoration (pulse, float, spin) that stops for reduce motion.
extension ReduceMotionLoop on AnimationController {
  /// Call from `didChangeDependencies` instead of `..repeat()` in
  /// `initState`: loops normally, but parks at [rest] (the resting look,
  /// e.g. 0.5 for a tween that swings around its normal size) while the
  /// user asks for less motion. Picks up again if the setting changes.
  void loopUnlessReduced(
    BuildContext context, {
    bool reverse = false,
    double rest = 0,
  }) {
    if (reduceMotionOf(context)) {
      if (isAnimating) stop();
      value = rest;
    } else if (!isAnimating) {
      repeat(reverse: reverse);
    }
  }
}

/// Fixed child-mode palette. Each accent has a darker "edge" used for the
/// solid bottom edge of sticker cards and buttons, and an ink color that
/// keeps text on the accent at WCAG AA.
@immutable
class ChildAccent {
  const ChildAccent({
    required this.fill,
    required this.edge,
    required this.onFill,
  });

  final Color fill;
  final Color edge;
  final Color onFill;
}

class ChildPalette {
  ChildPalette._();

  static const Color ink = Color(0xFF1B2559);
  static const Color inkSoft = Color(0xFF4A5380);

  // Light: the splash sky. Dark: a night sky, never plain navy.
  static const Color skyTop = Color(0xFFD9D4FF);
  static const Color skyBottom = Color(0xFFEAF6FF);
  static const Color nightTop = Color(0xFF1B1A4B);
  static const Color nightBottom = Color(0xFF101736);

  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF232A5C);
  static const Color cardEdgeLight = Color(0xFFCBD3F5);
  static const Color cardEdgeDark = Color(0xFF14183D);

  static const ChildAccent teal = ChildAccent(
    fill: Color(0xFF19B8C9),
    edge: Color(0xFF0E8C9A),
    onFill: ink,
  );
  static const ChildAccent pink = ChildAccent(
    fill: Color(0xFFFF7DB4),
    edge: Color(0xFFD9518C),
    onFill: ink,
  );
  static const ChildAccent sun = ChildAccent(
    fill: Color(0xFFFFC93C),
    edge: Color(0xFFD99A0B),
    onFill: ink,
  );
  static const ChildAccent leaf = ChildAccent(
    fill: Color(0xFF4FD08A),
    edge: Color(0xFF2A9E60),
    onFill: ink,
  );
  static const ChildAccent violet = ChildAccent(
    fill: Color(0xFF6B4CE6),
    edge: Color(0xFF4A30B8),
    onFill: Color(0xFFFFFFFF),
  );

  static const List<ChildAccent> accents = <ChildAccent>[
    teal,
    pink,
    sun,
    leaf,
    violet,
  ];

  static List<Color> skyGradient(Brightness brightness) {
    return brightness == Brightness.dark
        ? const <Color>[nightTop, nightBottom]
        : const <Color>[skyTop, skyBottom];
  }

  static Color card(Brightness brightness) =>
      brightness == Brightness.dark ? cardDark : cardLight;

  static Color cardEdge(Brightness brightness) =>
      brightness == Brightness.dark ? cardEdgeDark : cardEdgeLight;

  static Color text(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFFF4F5FF) : ink;

  static Color textSoft(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFFC9CDF2) : inkSoft;
}

/// Brand assets reused across screens.
class AppBrandAssets {
  AppBrandAssets._();

  /// The two kids from the splash screen. Transparent background.
  static const String mascot = 'assets/images/boy.png';
  static const String logo = 'assets/icons/kinderworld-logo.png';
}
