part of 'learn_screen.dart';

enum _ArcadeKind {
  catchStars,
  whackAnimal,
  balloons,
  turtleRun,
  funnyPaint,
  fishFeeding
}

const List<_ArcadeGameConfig> _arcadeGames = [
  _ArcadeGameConfig(
      title: 'Catch the Falling Stars',
      image: 'assets/images/star.png',
      accent: Color(0xFFFFC145),
      icon: Icons.auto_awesome_rounded,
      kind: _ArcadeKind.catchStars),
  _ArcadeGameConfig(
      title: 'Whack the Animal',
      image: 'assets/images/edu_animals.png',
      accent: Color(0xFFFF8A65),
      icon: Icons.pets_rounded,
      kind: _ArcadeKind.whackAnimal),
  _ArcadeGameConfig(
      title: 'Pop the Balloons',
      image: 'assets/images/small_stars.png',
      accent: Color(0xFFEC407A),
      icon: Icons.air_rounded,
      kind: _ArcadeKind.balloons),
  _ArcadeGameConfig(
      title: 'Turtle Run',
      image: 'assets/images/skill_sports.png',
      accent: Color(0xFF66BB6A),
      icon: Icons.directions_run_rounded,
      kind: _ArcadeKind.turtleRun),
  _ArcadeGameConfig(
      title: 'Funny Paint',
      image: 'assets/images/skill_drawing.png',
      accent: Color(0xFFAB47BC),
      icon: Icons.draw_rounded,
      kind: _ArcadeKind.funnyPaint),
  _ArcadeGameConfig(
      title: 'Fish Feeding',
      image: 'assets/images/edu_science.png',
      accent: Color(0xFF29B6F6),
      icon: Icons.water_rounded,
      kind: _ArcadeKind.fishFeeding),
];

/// Opens one arcade game (0 = stars, 1 = animal, 2 = balloons, 3 = turtle,
/// 4 = paint, 5 = fish), for tests and the design preview. In the app they
/// open from the games page.
@visibleForTesting
Widget arcadeGameScreenForTesting(int index) =>
    _FunArcadeGameScreen(config: _arcadeGames[index]);

class _FunArcadeGameScreen extends StatefulWidget {
  final _ArcadeGameConfig config;
  const _FunArcadeGameScreen({required this.config});

  @override
  State<_FunArcadeGameScreen> createState() => _FunArcadeGameScreenState();
}

class _FunArcadeGameScreenState extends State<_FunArcadeGameScreen> {
  final _audio = _GameAudioController();
  final _random = math.Random();
  final List<Offset> _paintDots = [];
  Timer? _timer;
  int _levelIndex = 0;
  int _unlockedIndex = 0;
  int _score = 0;
  int _remaining = 30;
  int _activeHole = 0;
  int _mistakes = 0;
  double _x = 0.5;
  double _y = 0.15;
  double _basket = 0.5;
  double _runnerY = 0;
  double _runnerVelocity = 0;
  double _obstacleX = 1.1;
  bool _finished = false;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  int get _target => 8 + (_levelIndex * 3);
  int get _duration => math.max(16, 30 - (_levelIndex * 2));
  String get _title =>
      _isArabic ? _titleAr(widget.config.kind) : widget.config.title;
  String get _subtitle => _isArabic
      ? _subtitleAr(widget.config.kind)
      : _subtitleEn(widget.config.kind);

  @override
  void initState() {
    super.initState();
    unawaited(_audio.startBackground('sounds/games/memory_bg.mp3'));
    unawaited(_loadUnlockedIndex());
  }

  Future<void> _loadUnlockedIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final saved =
        prefs.getInt('arcade_unlocked_${widget.config.kind.name}') ?? 0;
    if (!mounted) return;
    setState(() {
      _unlockedIndex = saved;
      _levelIndex = saved;
    });
    _startLevel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_audio.dispose());
    super.dispose();
  }

  void _startLevel() {
    _timer?.cancel();
    _score = 0;
    _mistakes = 0;
    _remaining = _duration;
    _finished = false;
    _paintDots.clear();
    _basket = 0.5;
    _x = 0.2 + _random.nextDouble() * 0.6;
    _y = widget.config.kind == _ArcadeKind.catchStars ? -0.05 : 0.2;
    _activeHole = _random.nextInt(6);
    _runnerY = 0;
    _runnerVelocity = 0;
    _obstacleX = 1.1;
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) => _tick());
    setState(() {});
  }

  void _tick() {
    if (!mounted || _finished) return;
    switch (widget.config.kind) {
      case _ArcadeKind.catchStars:
        _y += 0.05 + (_levelIndex * 0.012);
        if (_y > 0.84) {
          if ((_x - _basket).abs() < 0.12) {
            _score++;
          } else {
            _mistakes++;
          }
          _x = 0.1 + _random.nextDouble() * 0.8;
          _y = -0.05;
        }
        break;
      case _ArcadeKind.whackAnimal:
        _activeHole = _random.nextInt(6);
        break;
      case _ArcadeKind.balloons:
        _y -= 0.05 + (_levelIndex * 0.01);
        if (_y < -0.08) {
          _mistakes++;
          _x = 0.12 + _random.nextDouble() * 0.76;
          _y = 1.04;
        }
        break;
      case _ArcadeKind.turtleRun:
        _runnerVelocity -= 0.05;
        _runnerY = (_runnerY + _runnerVelocity).clamp(0.0, 0.46);
        if (_runnerY == 0 && _runnerVelocity < 0) _runnerVelocity = 0;
        _obstacleX -= 0.07 + (_levelIndex * 0.01);
        if (_obstacleX < -0.1) {
          _score++;
          _obstacleX = 1.1;
        }
        if ((_obstacleX - 0.2).abs() < 0.08 && _runnerY < 0.12) _mistakes++;
        break;
      case _ArcadeKind.funnyPaint:
        break;
      case _ArcadeKind.fishFeeding:
        _x += 0.07;
        if (_x > 0.9) _x = 0.1;
        break;
    }
    if (DateTime.now().millisecond < 140) _remaining--;
    if (_score >= _target) {
      _finish(true);
      return;
    }
    if (_remaining <= 0 || _mistakes >= 3) {
      _finish(false);
      return;
    }
    setState(() {});
  }

  void _onActionTap([Offset? local]) {
    if (_finished) return;
    switch (widget.config.kind) {
      case _ArcadeKind.catchStars:
        break;
      case _ArcadeKind.whackAnimal:
        _score++;
        break;
      case _ArcadeKind.balloons:
        _score++;
        _x = 0.12 + _random.nextDouble() * 0.76;
        _y = 1.04;
        break;
      case _ArcadeKind.turtleRun:
        if (_runnerY <= 0.02) _runnerVelocity = 0.22;
        break;
      case _ArcadeKind.funnyPaint:
        if (local != null) {
          _paintDots.add(local);
          if (_paintDots.length % 8 == 0) _score++;
        }
        break;
      case _ArcadeKind.fishFeeding:
        if ((_x - 0.5).abs() < 0.18) {
          _score += _levelIndex >= 4 ? 2 : 1;
        } else {
          _mistakes++;
        }
        break;
    }
    unawaited(_audio.playEffect('sounds/games/puzzle_tap.mp3',
        fallback: SystemSoundType.click));
    setState(() {});
  }

  Future<void> _finish(bool won) async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    if (won) {
      _unlockedIndex = math.max(_unlockedIndex, (_levelIndex + 1).clamp(0, 4));
      unawaited(SharedPreferences.getInstance().then((prefs) => prefs.setInt(
            'arcade_unlocked_${widget.config.kind.name}',
            _unlockedIndex,
          )));
      unawaited(_audio.playEffect('sounds/games/puzzle_win.mp3',
          fallback: SystemSoundType.alert));
    } else {
      unawaited(_audio.playEffect('sounds/games/puzzle_lose.mp3',
          fallback: SystemSoundType.click));
    }
    if (!mounted) return;
    final kidAccent = _arcadeAccent(widget.config.kind);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final brightness = Theme.of(dialogContext).brightness;
        return AlertDialog(
          backgroundColor: ChildPalette.card(brightness),
          surfaceTintColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (won)
                const KwMascot(height: 110)
              else
                Icon(
                  Icons.replay_circle_filled_rounded,
                  size: 64,
                  color: kidAccent.edge,
                ),
              const SizedBox(height: 12),
              Text(
                won
                    ? (_isArabic ? 'أحسنت!' : 'Well Done!')
                    : (_isArabic ? 'حاول مرة أخرى' : 'Try Again'),
                textAlign: TextAlign.center,
                style: AppFonts.childHeading(
                  Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: ChildPalette.text(brightness),
                      ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                won
                    ? (_isArabic
                        ? 'أنهيتَ المستوى بنجاح.'
                        : 'You cleared the level successfully.')
                    : (_isArabic
                        ? 'الجولة انتهت. أعد المحاولة.'
                        : 'The round is over. Give it another try.'),
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.bodyLarge?.copyWith(
                      color: ChildPalette.textSoft(brightness),
                    ),
              ),
              const SizedBox(height: 18),
              StickerButton(
                expand: false,
                accent: kidAccent,
                icon: won && _levelIndex < 4
                    ? Icons.arrow_forward_rounded
                    : Icons.refresh_rounded,
                label: won && _levelIndex < 4
                    ? (_isArabic ? 'التالي' : 'Next')
                    : (_isArabic ? 'إعادة' : 'Retry'),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (won && _levelIndex < 4) setState(() => _levelIndex++);
                  _startLevel();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return _GameScaffold(
      title: _title,
      subtitle: _subtitle,
      accent: widget.config.accent,
      trailing: Material(
        color: ChildPalette.card(brightness),
        shape: const CircleBorder(),
        elevation: 1,
        child: IconButton(
          icon: const Icon(Icons.refresh_rounded),
          color: ChildPalette.text(brightness),
          tooltip: _isArabic ? 'إعادة' : 'Reset',
          onPressed: _startLevel,
        ),
      ),
      // The header already shows the game name and the card under it the
      // how-to line, so the old hero card (both again) is gone.
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _ArcadeLevelStrip(
            accent: _arcadeAccent(widget.config.kind),
            isArabic: _isArabic,
            currentLevel: _levelIndex,
            unlockedLevel: _unlockedIndex,
            onSelect: (index) {
              setState(() => _levelIndex = index);
              _startLevel();
            }),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: _PuzzleStatCard(
                  icon: Icons.flag_rounded,
                  label: _isArabic ? 'الهدف' : 'Goal',
                  value: '$_score/$_target',
                  accent: widget.config.accent)),
          const SizedBox(width: 12),
          Expanded(
              child: _PuzzleStatCard(
                  icon: Icons.timer_rounded,
                  label: _isArabic ? 'الوقت' : 'Time',
                  value: _formatArcadeMiniTime(_remaining),
                  accent: const Color(0xFF5C6BC0))),
          const SizedBox(width: 12),
          Expanded(
              child: _PuzzleStatCard(
                  icon: Icons.error_outline_rounded,
                  label: _isArabic ? 'الأخطاء' : 'Mistakes',
                  value: '$_mistakes/3',
                  accent: Colors.redAccent)),
        ]),
        const SizedBox(height: 18),
        _buildArena(),
        if (widget.config.kind == _ArcadeKind.turtleRun) ...[
          const SizedBox(height: 14),
          StickerButton(
            accent: _arcadeAccent(widget.config.kind),
            icon: Icons.arrow_upward_rounded,
            label: _isArabic ? 'اقفز' : 'Jump',
            onPressed: _onActionTap,
          ),
        ],
      ]),
    );
  }

  Widget _buildArena() {
    return LayoutBuilder(builder: (context, constraints) {
      final height = math.min(330.0, constraints.maxWidth * 0.82);
      return GestureDetector(
        onHorizontalDragUpdate: widget.config.kind == _ArcadeKind.catchStars
            ? (d) => setState(() => _basket =
                (_basket + d.delta.dx / constraints.maxWidth).clamp(0.12, 0.88))
            : null,
        onTapDown: widget.config.kind == _ArcadeKind.funnyPaint
            ? (d) => _onActionTap(d.localPosition)
            : widget.config.kind == _ArcadeKind.fishFeeding
                ? (_) => _onActionTap()
                : null,
        // The play area sits on a sticker card edge like the other games.
        child: StickerCard(
          padding: EdgeInsets.zero,
          radius: 28,
          clip: true,
          child: Container(
            width: constraints.maxWidth,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                  colors: _arenaColors(widget.config.kind),
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter),
            ),
            child: Stack(children: [
              if (widget.config.kind == _ArcadeKind.catchStars) ...[
                Positioned(
                    left: _x * constraints.maxWidth,
                    top: _y * height,
                    child: const Icon(Icons.star_rounded,
                        color: Color(0xFFFFD54F), size: 34)),
                Positioned(
                    left: (_basket * constraints.maxWidth) - 38,
                    bottom: 18,
                    child: Container(
                        width: 76,
                        height: 40,
                        decoration: BoxDecoration(
                            color: const Color(0xFFFFB300),
                            borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.shopping_basket_rounded,
                            color: Colors.white))),
              ],
              if (widget.config.kind == _ArcadeKind.whackAnimal)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(18),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16),
                  itemBuilder: (context, index) => GestureDetector(
                      onTap: index == _activeHole ? _onActionTap : null,
                      child: Container(
                          decoration: BoxDecoration(
                              color: const Color(0xFF6D4C41),
                              borderRadius: BorderRadius.circular(22)),
                          child: Center(
                              child: AnimatedScale(
                                  scale: index == _activeHole ? 1 : 0.2,
                                  duration: const Duration(milliseconds: 180),
                                  child: Icon(
                                      index == _activeHole &&
                                              _levelIndex >= 2 &&
                                              index == 5
                                          ? Icons.warning_amber_rounded
                                          : Icons.pets_rounded,
                                      size: 38,
                                      color: index == _activeHole &&
                                              _levelIndex >= 2 &&
                                              index == 5
                                          ? Colors.redAccent
                                          : Colors.white))))),
                ),
              if (widget.config.kind == _ArcadeKind.balloons)
                Positioned(
                    left: _x * constraints.maxWidth,
                    top: _y * height,
                    child: GestureDetector(
                        onTap: _onActionTap,
                        child: Column(children: [
                          Container(
                              width: 46,
                              height: 56,
                              decoration: BoxDecoration(
                                  color: widget.config.accent,
                                  borderRadius: BorderRadius.circular(24)),
                              child: const Icon(Icons.air_rounded,
                                  color: Colors.white)),
                          Container(
                              width: 2, height: 18, color: Colors.grey.shade400)
                        ]))),
              if (widget.config.kind == _ArcadeKind.turtleRun) ...[
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                        height: 48,
                        decoration: const BoxDecoration(
                            color: Color(0xFF8BC34A),
                            borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(28))))),
                Positioned(
                    left: 46,
                    bottom: 18 + (_runnerY * height),
                    child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                            color: widget.config.accent,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.bug_report_rounded,
                            color: Colors.white))),
                Positioned(
                    left: _obstacleX * constraints.maxWidth,
                    bottom: 18,
                    child: Icon(
                        _levelIndex == 4
                            ? Icons.crisis_alert_rounded
                            : Icons.landscape_rounded,
                        size: _levelIndex == 4 ? 46 : 34,
                        color: _levelIndex == 4
                            ? Colors.redAccent
                            : const Color(0xFF6D4C41))),
              ],
              if (widget.config.kind == _ArcadeKind.funnyPaint) ...[
                ..._paintDots.map((dot) => Positioned(
                    left: dot.dx - 10,
                    top: dot.dy - 10,
                    child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                            color: widget.config.accent
                                .withValuesCompat(alpha: 0.7),
                            shape: BoxShape.circle)))),
                Center(
                    child: Icon(Icons.palette_rounded,
                        size: 120,
                        color: widget.config.accent
                            .withValuesCompat(alpha: 0.08))),
              ],
              if (widget.config.kind == _ArcadeKind.fishFeeding) ...[
                Positioned(
                    left: _x * constraints.maxWidth,
                    top: height * 0.48,
                    child: const Icon(Icons.phishing_rounded,
                        color: Colors.white, size: 40)),
                const Positioned(
                    left: 18,
                    top: 18,
                    child:
                        Icon(Icons.touch_app_rounded, color: Colors.white70)),
              ],
            ]),
          ),
        ),
      );
    });
  }
}

/// Five level tiles in one row (no sideways scrolling): the current level is
/// filled with the game's colour, locked ones show a lock over the number.
class _ArcadeLevelStrip extends StatelessWidget {
  final ChildAccent accent;
  final bool isArabic;
  final int currentLevel;
  final int unlockedLevel;
  final ValueChanged<int> onSelect;
  const _ArcadeLevelStrip(
      {required this.accent,
      required this.isArabic,
      required this.currentLevel,
      required this.unlockedLevel,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Row(
      children: [
        for (var index = 0; index < 5; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: _tile(context, brightness, index)),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, Brightness brightness, int index) {
    final unlocked = index <= unlockedLevel;
    final selected = index == currentLevel;
    final number = '${index + 1}';
    final name = isArabic ? 'المستوى $number' : 'Level $number';
    final ink = selected
        ? accent.onFill
        : unlocked
            ? ChildPalette.text(brightness)
            : ChildPalette.textSoft(brightness).withValuesCompat(alpha: 0.6);
    return Semantics(
      container: true,
      selected: selected,
      label: unlocked ? null : (isArabic ? '$name، مقفول' : '$name, locked'),
      child: StickerCard(
        onTap: unlocked ? () => onSelect(index) : null,
        semanticLabel: unlocked ? name : null,
        color: selected ? accent.fill : null,
        edgeColor: selected ? accent.edge : null,
        radius: 18,
        edgeHeight: 4,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ExcludeSemantics(
          child: SizedBox(
            height: 40,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!unlocked) Icon(Icons.lock_rounded, size: 14, color: ink),
                Text(
                  number,
                  style: AppFonts.childHeading(
                    TextStyle(
                      fontSize: unlocked ? 22 : 16,
                      fontWeight: FontWeight.w800,
                      color: ink,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Drawn cover for an arcade game on the games page, or null when [rawTitle]
/// is not an arcade game.
Widget? _arcadeCoverFor(String rawTitle) {
  for (final game in _arcadeGames) {
    if (game.title == rawTitle) return _ArcadeCoverArt(config: game);
  }
  return null;
}

/// The game's play-area colours with its icon on a round white sticker,
/// so each arcade game has its own cover instead of an unrelated photo.
class _ArcadeCoverArt extends StatelessWidget {
  const _ArcadeCoverArt({required this.config});

  final _ArcadeGameConfig config;

  @override
  Widget build(BuildContext context) {
    final accent = _arcadeAccent(config.kind);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _arenaColors(config.kind),
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.25),
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: accent.fill, width: 4),
          ),
          child: Icon(config.icon, size: 40, color: accent.edge),
        ),
      ),
    );
  }
}

/// The child palette colour each game uses for its buttons and level tiles.
ChildAccent _arcadeAccent(_ArcadeKind kind) => switch (kind) {
      _ArcadeKind.catchStars => ChildPalette.sun,
      _ArcadeKind.whackAnimal => ChildPalette.teal,
      _ArcadeKind.balloons => ChildPalette.pink,
      _ArcadeKind.turtleRun => ChildPalette.leaf,
      _ArcadeKind.funnyPaint => ChildPalette.violet,
      _ArcadeKind.fishFeeding => ChildPalette.teal,
    };

class _ArcadeGameConfig {
  final String title;
  final String image;
  final Color accent;
  final IconData icon;
  final _ArcadeKind kind;
  const _ArcadeGameConfig(
      {required this.title,
      required this.image,
      required this.accent,
      required this.icon,
      required this.kind});
}

List<Color> _arenaColors(_ArcadeKind kind) => switch (kind) {
      _ArcadeKind.catchStars => const [Color(0xFF102A56), Color(0xFF4527A0)],
      _ArcadeKind.whackAnimal => const [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
      _ArcadeKind.balloons => const [Color(0xFFFFF0F6), Color(0xFFE1F5FE)],
      _ArcadeKind.turtleRun => const [Color(0xFFB2EBF2), Color(0xFFE8F5E9)],
      _ArcadeKind.funnyPaint => const [Color(0xFFFFFBFE), Color(0xFFF3E5F5)],
      _ArcadeKind.fishFeeding => const [Color(0xFF81D4FA), Color(0xFF0288D1)]
    };
String _formatArcadeMiniTime(int seconds) =>
    '${(seconds < 0 ? 0 : seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds < 0 ? 0 : seconds % 60).toString().padLeft(2, '0')}';
String _titleAr(_ArcadeKind kind) => switch (kind) {
      _ArcadeKind.catchStars => 'التقاط النجوم',
      _ArcadeKind.whackAnimal => 'اضرب الحيوان',
      _ArcadeKind.balloons => 'فرقعة البالونات',
      _ArcadeKind.turtleRun => 'جري السلحفاة',
      _ArcadeKind.funnyPaint => 'الرسم المرح',
      _ArcadeKind.fishFeeding => 'إطعام السمك'
    };
String _subtitleAr(_ArcadeKind kind) => switch (kind) {
      _ArcadeKind.catchStars => 'حرّك السلة والتقط النجوم بسرعة.',
      _ArcadeKind.whackAnimal => 'اضغط بسرعة على الحيوان الظاهر.',
      _ArcadeKind.balloons => 'فرقع البالونات قبل أن تختفي.',
      _ArcadeKind.turtleRun => 'اقفز فوق العوائق حتى النهاية.',
      _ArcadeKind.funnyPaint => 'ارسم بحرية وأنهِ تحدي الفن.',
      _ArcadeKind.fishFeeding => 'أطعم السمكة في الوقت المناسب.'
    };
String _subtitleEn(_ArcadeKind kind) => switch (kind) {
      _ArcadeKind.catchStars => 'Move the basket and catch the stars quickly.',
      _ArcadeKind.whackAnimal => 'Tap the animal as soon as it pops up.',
      _ArcadeKind.balloons => 'Pop the balloons before they disappear.',
      _ArcadeKind.turtleRun => 'Jump over obstacles and survive the run.',
      _ArcadeKind.funnyPaint => 'Paint freely and complete the art challenge.',
      _ArcadeKind.fishFeeding => 'Feed the fish at the perfect moment.'
    };
