// ignore_for_file: unused_element

part of 'learn_screen.dart';

class PremiumMemoryMatchGameScreen extends ConsumerStatefulWidget {
  const PremiumMemoryMatchGameScreen({super.key});

  @override
  ConsumerState<PremiumMemoryMatchGameScreen> createState() =>
      _PremiumMemoryMatchGameScreenState();
}

class _PremiumMemoryMatchGameScreenState
    extends ConsumerState<PremiumMemoryMatchGameScreen>
    with _GameVisibilityGuard {
  static final List<_MemoryLevel> _levels = List.generate(50, (index) {
    const accents = [
      Color(0xFF19B8C9), // ChildPalette.teal
      Color(0xFFFF7DB4), // ChildPalette.pink
      Color(0xFFFFC93C), // ChildPalette.sun
      Color(0xFF4FD08A), // ChildPalette.leaf
      Color(0xFF6B4CE6), // ChildPalette.violet
    ];
    final number = index + 1;
    final pairCount = 3 + (index ~/ 5);
    final safePairCount = pairCount > 12 ? 12 : pairCount;
    final rawTime = 80 - index;
    final time = rawTime < 34 ? 34 : rawTime;
    return _MemoryLevel(
      id: 'premium_memory_$number',
      pairCount: safePairCount,
      timeLimitSeconds: time,
      accent: accents[index % accents.length],
    );
  });

  static const String _memoryCardsFolder = 'assets/images/memory_match/cards/';

  static const List<String> _memoryCardAssets = [
    'assets/images/memory_match/cards/5971890951665946091_121.jpg',
    'assets/images/memory_match/cards/5971890951665946092_120.jpg',
    'assets/images/memory_match/cards/5971890951665946093_120.jpg',
    'assets/images/memory_match/cards/5971890951665946094_120.jpg',
    'assets/images/memory_match/cards/5971890951665946095_120.jpg',
    'assets/images/memory_match/cards/5971890951665946096_120.jpg',
    'assets/images/memory_match/cards/5971890951665946097_120.jpg',
    'assets/images/memory_match/cards/5971890951665946098_120.jpg',
    'assets/images/memory_match/cards/5971890951665946099_120.jpg',
    'assets/images/memory_match/cards/5971890951665946100_121.jpg',
    'assets/images/memory_match/cards/5971890951665946101_120.jpg',
    'assets/images/memory_match/cards/5971890951665946102_120.jpg',
    'assets/images/memory_match/cards/5971890951665946103_120.jpg',
    'assets/images/memory_match/cards/5971890951665946104_120.jpg',
    'assets/images/memory_match/cards/5971890951665946105_120.jpg',
    'assets/images/memory_match/cards/5971890951665946106_120.jpg',
    'assets/images/memory_match/cards/5971890951665946107_120.jpg',
    'assets/images/memory_match/cards/5971890951665946108_120.jpg',
    'assets/images/memory_match/cards/5971890951665946109_120.jpg',
    'assets/images/memory_match/cards/5971890951665946110_120.jpg',
    'assets/images/memory_match/cards/5971890951665946111_120.jpg',
    'assets/images/memory_match/cards/5971890951665946112_121.jpg',
    'assets/images/memory_match/cards/5971890951665946113_120.jpg',
    'assets/images/memory_match/cards/5971890951665946114_120.jpg',
    'assets/images/memory_match/cards/5971890951665946115_120.jpg',
    'assets/images/memory_match/cards/5971890951665946116_120.jpg',
    'assets/images/memory_match/cards/5971890951665946117_121.jpg',
    'assets/images/memory_match/cards/5971890951665946118_120.jpg',
    'assets/images/memory_match/cards/5971890951665946119_120.jpg',
    'assets/images/memory_match/cards/5971890951665946120_120.jpg',
    'assets/images/memory_match/cards/5971890951665946121_120.jpg',
    'assets/images/memory_match/cards/5971890951665946122_120.jpg',
    'assets/images/memory_match/cards/5971890951665946123_120.jpg',
    'assets/images/memory_match/cards/5971890951665946124_121.jpg',
    'assets/images/memory_match/cards/5971890951665946125_120.jpg',
    'assets/images/memory_match/cards/5971890951665946126_121.jpg',
    'assets/images/memory_match/cards/5971890951665946127_120.jpg',
    'assets/images/memory_match/cards/5971890951665946128_121.jpg',
    'assets/images/memory_match/cards/5971890951665946129_120.jpg',
    'assets/images/memory_match/cards/5971890951665946130_121.jpg',
    'assets/images/memory_match/cards/5971890951665946131_120.jpg',
    'assets/images/memory_match/cards/5971890951665946132_121.jpg',
    'assets/images/memory_match/cards/5971890951665946133_121.jpg',
    'assets/images/memory_match/cards/5971890951665946134_120.jpg',
    'assets/images/memory_match/cards/5971890951665946135_120.jpg',
    'assets/images/memory_match/cards/5971890951665946136_120.jpg',
    'assets/images/memory_match/cards/5971890951665946137_121.jpg',
    'assets/images/memory_match/cards/5971890951665946138_120.jpg',
    'assets/images/memory_match/cards/5971890951665946139_120.jpg',
    'assets/images/memory_match/cards/5971890951665946140_120.jpg',
    'assets/images/memory_match/cards/5971890951665946141_120.jpg',
    'assets/images/memory_match/cards/5971890951665946142_121.jpg',
    'assets/images/memory_match/cards/5971890951665946143_120.jpg',
    'assets/images/memory_match/cards/5971890951665946144_120.jpg',
  ];

  final _GameAudioController _audio = _GameAudioController();
  late _MemoryLevel _selectedLevel;
  List<_MemoryToken> _tokenPool = const [];
  List<_MemoryCardData> _cards = const [];
  Timer? _timer;
  int? _firstIndex;
  bool _busy = false;
  bool _isPreviewing = false;
  bool _isLoadingAssets = true;
  bool _isLost = false;
  bool _didShowWinDialog = false;
  bool _isRecordingCompletion = false;
  int _moves = 0;
  int _secondsElapsed = 0;
  int _remainingSeconds = 0;
  int _bestStars = 0;
  Map<String, int> _bestStarsByLevel = const {};

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  int get _matchedPairs => _cards.where((card) => card.isMatched).length ~/ 2;
  bool get _finished => _matchedPairs == _selectedLevel.pairCount;
  bool get _canPlayCurrentLevel =>
      _tokenPool.length >= _selectedLevel.pairCount;
  int get _memoryUnlockedLevelIndex {
    var unlocked = 0;
    for (var i = 0; i < _levels.length - 1; i++) {
      final stars = _bestStarsByLevel[_levels[i].id] ?? 0;
      if (stars > 0) {
        unlocked = i + 1;
      } else {
        break;
      }
    }
    return unlocked;
  }

  int _starsForLevel(_MemoryLevel level) => _bestStarsByLevel[level.id] ?? 0;

  int get _scorePoints {
    final matchPoints = _matchedPairs * 20;
    final timeBonus = _remainingSeconds * 2;
    final efficiencyBonus =
        math.max(0, (_selectedLevel.pairCount * 6) - _moves);
    return matchPoints + timeBonus + efficiencyBonus;
  }

  @override
  void initState() {
    super.initState();
    _selectedLevel = _levels.first;
    _remainingSeconds = _selectedLevel.timeLimitSeconds;
    if (!kIsWeb) {
      unawaited(
        _audio.startBackground('sounds/games/memory_bg.mp3', volume: 0.18),
      );
    }
    _loadBestStars();
    _loadLevelAssets();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_audio.dispose());
    super.dispose();
  }

  @override
  void onGameBecameHidden() {
    // Stop counting down and silence the music while the child is on another
    // tab, so leaving the game without pressing back doesn't drain the timer.
    _timer?.cancel();
    unawaited(_audio.stopBackground());
  }

  @override
  void onGameBecameVisible() {
    if (!kIsWeb) {
      unawaited(
        _audio.startBackground('sounds/games/memory_bg.mp3', volume: 0.18),
      );
    }
    if (!_isPreviewing &&
        !_finished &&
        !_isLost &&
        _canPlayCurrentLevel &&
        _cards.isNotEmpty) {
      _startTimer();
    }
  }

  Future<void> _loadLevelAssets() async {
    try {
      final tokens = <_MemoryToken>[];
      for (var i = 0; i < _memoryCardAssets.length; i++) {
        final assetPath = _memoryCardAssets[i];
        final cardNumber = i + 1;
        tokens.add(
          _MemoryToken(
            imagePath: assetPath,
            label: 'Card $cardNumber',
            arabicLabel: 'بطاقة $cardNumber',
            color: const Color(0xFFFFD76A),
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _tokenPool = tokens;
        _isLoadingAssets = false;
      });
      _resetGame();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _tokenPool = const [];
        _cards = const [];
        _isLoadingAssets = false;
      });
      _timer?.cancel();
    }
  }

  bool _isMemoryImageAsset(String assetPath) {
    final lower = assetPath.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.webp');
  }

  Future<void> _loadBestStars() async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, int>{};
    for (final level in _levels) {
      map[level.id] = prefs.getInt('memory_best_stars_${level.id}') ?? 0;
    }
    if (!mounted) return;
    setState(() {
      _bestStarsByLevel = map;
      _bestStars = map[_selectedLevel.id] ?? 0;
    });
    // Resume at the highest unlocked level instead of always restarting at 1,
    // so leaving and re-entering (or a web refresh) keeps the player's progress.
    final resumeLevel = _levels[_memoryUnlockedLevelIndex];
    if (resumeLevel.id != _selectedLevel.id) {
      _changeLevel(resumeLevel);
    }
  }

  Future<void> _saveBestStars(int stars) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt('memory_best_stars_${_selectedLevel.id}') ?? 0;
    final best = stars > current ? stars : current;
    if (stars > current) {
      await prefs.setInt('memory_best_stars_${_selectedLevel.id}', stars);
    }
    if (!mounted) return;
    setState(() {
      _bestStars = best;
      _bestStarsByLevel = {
        ..._bestStarsByLevel,
        _selectedLevel.id: best,
      };
    });
  }

  void _resetGame() {
    if (!_canPlayCurrentLevel) {
      _timer?.cancel();
      setState(() {
        _cards = const [];
        _firstIndex = null;
        _busy = false;
        _isPreviewing = false;
        _moves = 0;
        _secondsElapsed = 0;
        _remainingSeconds = _selectedLevel.timeLimitSeconds;
        _isLost = false;
        _didShowWinDialog = false;
      });
      return;
    }

    final tokens = List<_MemoryToken>.from(_tokenPool)..shuffle();
    final selectedTokens = tokens.take(_selectedLevel.pairCount).toList();
    final cards = <_MemoryCardData>[];
    for (final token in selectedTokens) {
      cards.add(_MemoryCardData(token: token));
      cards.add(_MemoryCardData(token: token));
    }
    cards.shuffle();
    for (final card in cards) {
      card.isFaceUp = true;
    }

    _timer?.cancel();
    setState(() {
      _cards = cards;
      _firstIndex = null;
      _busy = false;
      _isPreviewing = false;
      _moves = 0;
      _secondsElapsed = 0;
      _remainingSeconds = _selectedLevel.timeLimitSeconds;
      _isLost = false;
      _didShowWinDialog = false;
    });
    unawaited(_runOpeningPreview());
  }

  Future<void> _runOpeningPreview() async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    setState(() {
      for (final card in _cards) {
        if (!card.isMatched) {
          card.isFaceUp = false;
        }
      }
      _isPreviewing = false;
      _firstIndex = null;
      _busy = false;
    });
    _startTimer();
  }

  void _changeLevel(_MemoryLevel level) {
    setState(() {
      _selectedLevel = level;
      _remainingSeconds = level.timeLimitSeconds;
      _isLost = false;
      _bestStars = _bestStarsByLevel[level.id] ?? 0;
    });
    _resetGame();
  }

  Future<void> _openMemoryLevelPicker() async {
    final picked = await Navigator.of(context).push<_MemoryLevel>(
      MaterialPageRoute(
        builder: (context) => _MemoryLevelGridScreen(
          title: _isArabic ? 'مستويات الذاكرة' : 'Memory Levels',
          accent: _selectedLevel.accent,
          levels: _levels,
          selectedLevel: _selectedLevel,
          labelBuilder: _memoryLevelLabel,
          unlockedIndex: _memoryUnlockedLevelIndex,
          starsForLevel: _starsForLevel,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _changeLevel(picked);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished || _isLost || !isGameVisible) return;
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        setState(() {
          _secondsElapsed += 1;
          _remainingSeconds = 0;
          _isLost = true;
        });
        unawaited(
          _audio.playEffect(
            'sounds/games/memory_lose.mp3',
            fallback: SystemSoundType.click,
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
            unawaited(_showLostDialog());
          }
        });
        return;
      }
      setState(() {
        _secondsElapsed += 1;
        _remainingSeconds -= 1;
      });
    });
  }

  Future<void> _flipCard(int index) async {
    if (_busy ||
        _isPreviewing ||
        _isLost ||
        _cards[index].isMatched ||
        _cards[index].isFaceUp) {
      return;
    }

    setState(() {
      _cards[index].isFaceUp = true;
    });

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    final firstIndex = _firstIndex!;
    setState(() => _moves += 1);

    if (_cards[firstIndex].token.imagePath == _cards[index].token.imagePath) {
      unawaited(
        _audio.playEffect(
          'sounds/games/memory_match.mp3',
          fallback: SystemSoundType.alert,
        ),
      );
      setState(() {
        _cards[firstIndex].isMatched = true;
        _cards[index].isMatched = true;
        _firstIndex = null;
      });
      if (_finished && !_didShowWinDialog) {
        _didShowWinDialog = true;
        _timer?.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
            unawaited(_showWinDialog());
          }
        });
      }
      return;
    }

    _busy = true;
    unawaited(
      _audio.playEffect(
        'sounds/games/memory_tap.mp3',
        fallback: SystemSoundType.click,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _cards[firstIndex].isFaceUp = false;
      _cards[index].isFaceUp = false;
      _firstIndex = null;
      _busy = false;
    });
  }

  int _calculateStars() {
    final perfectMoves = _selectedLevel.pairCount;
    final timeRatio = _remainingSeconds / _selectedLevel.timeLimitSeconds;
    if (_moves <= perfectMoves + 1 && timeRatio >= 0.32) return 3;
    if (_moves <= perfectMoves + 4 && timeRatio >= 0.16) return 2;
    return 1;
  }

  Future<void> _recordMemoryCompletion(int stars) async {
    if (_isRecordingCompletion) return;
    final childProfile = ref.read(currentChildProvider);
    if (childProfile == null) return;

    _isRecordingCompletion = true;
    try {
      await ref
          .read(progressControllerProvider.notifier)
          .recordActivityCompletion(
        childId: childProfile.id,
        activityId: 'game_memory_${_selectedLevel.id}',
        score: stars == 3 ? 100 : (stars == 2 ? 88 : 76),
        duration: math.max(1, (_secondsElapsed / 60).ceil()),
        xpEarned: 18 + (stars * 16) + (_selectedLevel.pairCount * 2),
        notes: 'Memory Match - ${_memoryLevelLabel(_selectedLevel)}',
        performanceMetrics: {
          'stars': stars,
          'moves': _moves,
          'time_seconds': _secondsElapsed,
          'time_remaining_seconds': _remainingSeconds,
          'pair_count': _selectedLevel.pairCount,
          'cards_count': _selectedLevel.pairCount * 2,
          'memory_score': _scorePoints,
          'image_pool': _memoryCardsFolder,
        },
      );
      // Award coins for this level (once per level via activityId dedup)
      await ref.read(gamificationStateProvider.notifier).recordActivity(
            childId: childProfile.id,
            type: ActivityType.play,
            category: 'entertaining',
            score: stars == 3 ? 100 : (stars == 2 ? 88 : 76),
            awardXp: false, // XP already added via recordActivityCompletion
            activityId: 'game_memory_${_selectedLevel.id}',
          );
    } finally {
      _isRecordingCompletion = false;
    }
  }

  Future<void> _showLostDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        title: Row(
          children: [
            Icon(Icons.timer_off_rounded,
                color: _accentOnCard(dialogContext, ChildPalette.pink.edge)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_isArabic ? 'انتهى الوقت' : 'Time Is Up'),
            ),
          ],
        ),
        content: Text(
          _isArabic
              ? 'انتهى الوقت قبل العثور على كل الأزواج. جرّب مرة أخرى!'
              : 'Time ran out before all pairs were matched. Try again!',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _resetGame();
            },
            child: Text(_isArabic ? 'إعادة' : 'Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingPanel() {
    return StickerCard(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: ChildPalette.violet.fill),
            const SizedBox(height: 14),
            Text(
              _isArabic
                  ? 'جار تحميل صور المستوى...'
                  : 'Loading level images...',
              style: TextStyle(
                color: ChildPalette.text(Theme.of(context).brightness),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemoryEmptyState() {
    // Only reachable when the card images are missing from the build: a
    // calm message for the child instead of developer instructions.
    return _LearnEmptyState(
      message: _isArabic
          ? 'صور اللعبة غير متاحة الآن. جرّب لاحقًا!'
          : 'The game pictures are not available right now. Try again later!',
    );
  }

  Future<void> _showWinDialog() async {
    final stars = _calculateStars();
    final earnedXp = 18 + (stars * 16) + (_selectedLevel.pairCount * 2);
    await _saveBestStars(stars);
    await _recordMemoryCompletion(stars);
    if (!mounted) return;

    showXpGainPopup(context, xp: earnedXp);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        title: Row(
          children: [
            Icon(Icons.emoji_events_rounded, color: ChildPalette.sun.edge),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_isArabic ? 'أحسنت!' : 'Well Done!'),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isArabic
                  ? 'وجدت كل الأزواج في ${_formatTime(_secondsElapsed)} وبعدد $_moves محاولة.'
                  : 'All pairs were matched in ${_formatTime(_secondsElapsed)} using $_moves tries.',
            ),
            const SizedBox(height: 14),
            _StarRow(stars: stars, accent: _selectedLevel.accent),
            const SizedBox(height: 12),
            Text(
              _isArabic
                  ? 'النتيجة: $_scorePoints نقطة'
                  : 'Score: $_scorePoints points',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _resetGame();
            },
            child: Text(_isArabic ? 'إعادة المستوى' : 'Replay'),
          ),
          if (_selectedLevel != _levels.last)
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _changeLevel(_levels[_levels.indexOf(_selectedLevel) + 1]);
              },
              child: Text(_isArabic ? 'المستوى التالي' : 'Next Level'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    updateGameVisibility(context);
    final cardCount = _selectedLevel.pairCount * 2;
    // Six cards sit in two full rows of three instead of 4 + 2.
    final crossAxisCount = cardCount <= 6 ? 3 : (cardCount <= 16 ? 4 : 5);
    final accent = _selectedLevel.accent;

    // Same frame as the puzzle games: the sky page, the round back button,
    // and one short line saying what to do.
    return _GameScaffold(
      title: _isArabic ? 'لعبة الذاكرة' : 'Memory Match',
      subtitle: _isArabic
          ? 'اقلب بطاقتين في كل مرة وابحث عن الصورتين المتشابهتين قبل انتهاء الوقت.'
          : 'Flip two cards at a time and find the matching pictures before the time runs out.',
      accent: accent,
      trailing: TextButton.icon(
        onPressed: _canPlayCurrentLevel ? _resetGame : null,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(_isArabic ? 'إعادة' : 'Reset'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LevelGridLauncher(
            title: _isArabic ? 'اختيار المستوى' : 'Choose Level',
            subtitle: _memoryLevelLabel(_selectedLevel),
            accent: accent,
            icon: Icons.grid_view_rounded,
            onTap: _openMemoryLevelPicker,
          ),
          const SizedBox(height: 14),
          _statsRow([
            _PuzzleStatCard(
              icon: Icons.favorite_rounded,
              label: _isArabic ? 'الأزواج' : 'Pairs',
              value: '$_matchedPairs/${_selectedLevel.pairCount}',
              accent: ChildPalette.pink.edge,
            ),
            _PuzzleStatCard(
              icon: Icons.touch_app_rounded,
              label: _isArabic ? 'المحاولات' : 'Moves',
              value: '$_moves',
              accent: ChildPalette.violet.fill,
            ),
            _PuzzleStatCard(
              icon: Icons.timer_rounded,
              label: _isArabic ? 'الوقت' : 'Time',
              value: _formatTime(_remainingSeconds),
              accent: _remainingSeconds <= 12
                  ? Colors.redAccent
                  : ChildPalette.teal.edge,
            ),
          ]),
          const SizedBox(height: 12),
          _statsRow([
            _PuzzleStatCard(
              icon: Icons.workspace_premium_rounded,
              label: _isArabic ? 'النتيجة' : 'Score',
              value: '$_scorePoints',
              accent: ChildPalette.sun.edge,
            ),
            _PuzzleStatCard(
              icon: Icons.stars_rounded,
              label: _isArabic ? 'أفضل نجوم' : 'Best Stars',
              value: '$_bestStars/3',
              accent: ChildPalette.sun.edge,
            ),
            _PuzzleStatCard(
              icon: Icons.lock_open_rounded,
              label: _isArabic ? 'المفتوح' : 'Open',
              value: '${_memoryUnlockedLevelIndex + 1}/${_levels.length}',
              accent: ChildPalette.leaf.edge,
            ),
          ]),
          const SizedBox(height: 18),
          if (_isLoadingAssets)
            _buildLoadingPanel()
          else if (_canPlayCurrentLevel)
            _buildBoard(crossAxisCount)
          else
            _buildMemoryEmptyState(),
          const SizedBox(height: 18),
          _buildHowToPlayCard(),
        ],
      ),
    );
  }

  Widget _statsRow(List<Widget> children) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _buildBoard(int crossAxisCount) {
    return StickerCard(
      padding: const EdgeInsets.all(14),
      child: Center(
        // Cards stop growing on a wide screen instead of turning into
        // huge tiles.
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: crossAxisCount * 130.0),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: crossAxisCount >= 5 ? 0.82 : 0.86,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, index) {
              final card = _cards[index];
              return _PremiumMemoryCardTile(
                card: card,
                accent: _selectedLevel.accent,
                onTap: () => _flipCard(index),
                // Says whether the card is open or already matched, so the
                // game can be followed with a screen reader.
                semanticLabel: _cardSemanticLabel(card, index),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHowToPlayCard() {
    final brightness = Theme.of(context).brightness;
    final steps = _isArabic
        ? const [
            'اقلب بطاقتين في كل مرة.',
            'إذا تطابقت الصورتان تبقيان مفتوحتين.',
            'جد كل الأزواج قبل انتهاء الوقت لتفتح المستوى التالي.',
          ]
        : const [
            'Flip two cards at a time.',
            'If the two pictures match, they stay open.',
            'Match every pair before the timer ends to unlock the next level.',
          ];
    return StickerCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_rounded,
                  color: _accentOnCard(context, ChildPalette.sun.edge)),
              const SizedBox(width: 10),
              Text(
                _isArabic ? 'كيف نلعب' : 'How to Play',
                style: AppFonts.childHeading(
                  TextStyle(
                    color: ChildPalette.text(brightness),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${i + 1}. ${steps[i]}',
                style: TextStyle(
                  color: ChildPalette.text(brightness),
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _cardSemanticLabel(_MemoryCardData card, int index) {
    final n = index + 1;
    if (card.isMatched) {
      return _isArabic ? 'بطاقة $n، تمت مطابقتها' : 'Card $n, matched';
    }
    if (card.isFaceUp) {
      return _isArabic ? 'بطاقة $n، مفتوحة' : 'Card $n, open';
    }
    return _isArabic ? 'بطاقة $n، مقلوبة' : 'Card $n, face down';
  }

  String _memoryLevelLabel(_MemoryLevel level) {
    final number = _levels.indexOf(level) + 1;
    return _isArabic
        ? 'المستوى $number - ${level.pairCount * 2} بطاقة'
        : 'Level $number - ${level.pairCount * 2} cards';
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// One memory card. Face down it is a violet sticker with a star; face up
/// it shows the picture on the page's card colour; a matched pair gets a
/// green edge.
class _PremiumMemoryCardTile extends StatelessWidget {
  final _MemoryCardData card;
  final Color accent;
  final VoidCallback onTap;
  final String semanticLabel;

  const _PremiumMemoryCardTile({
    required this.card,
    required this.accent,
    required this.onTap,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final showFront = card.isFaceUp || card.isMatched;
    const back = ChildPalette.violet;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: showFront ? 1 : 0),
          duration: reduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          builder: (context, value, child) {
            final angle = value * math.pi;
            final isFrontVisible = value >= 0.5;
            final edge = card.isMatched
                ? ChildPalette.leaf.edge
                : isFrontVisible
                    ? ChildPalette.cardEdge(brightness)
                    : back.edge;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: DecoratedBox(
                // Solid bottom edge, like the other sticker cards.
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isFrontVisible
                          ? ChildPalette.card(brightness)
                          : back.fill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: card.isMatched
                            ? ChildPalette.leaf.fill
                            : isFrontVisible
                                ? ChildPalette.cardEdge(brightness)
                                : Colors.white.withValuesCompat(alpha: 0.7),
                        width: card.isMatched ? 3 : 2,
                      ),
                    ),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..rotateY(isFrontVisible ? math.pi : 0),
                      child: isFrontVisible
                          ? Padding(
                              padding: const EdgeInsets.all(6),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(card.token.imagePath,
                                    fit: BoxFit.cover),
                              ),
                            )
                          : const Center(
                              child: Icon(
                                Icons.star_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
