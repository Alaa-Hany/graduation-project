// ignore_for_file: deprecated_member_use

import 'dart:io' show Platform;

import 'package:android_intent_plus/android_intent.dart';
import 'package:app_settings/app_settings.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:kinder_world/core/theme/app_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:intl/intl.dart';
import 'package:kinder_world/core/constants/app_constants.dart';
import 'package:kinder_world/core/localization/app_localizations.dart';
import 'package:kinder_world/core/models/ai_buddy_models.dart';
import 'package:kinder_world/core/providers/ai_buddy_provider.dart';
import 'package:kinder_world/core/providers/app_services.dart';
import 'package:kinder_world/core/providers/child_session_controller.dart';
import 'package:kinder_world/core/providers/gamification_provider.dart';
import 'package:kinder_world/core/services/ai_buddy_service.dart';
import 'package:kinder_world/core/services/gamification_service.dart';
import 'package:kinder_world/core/services/voice_tts_service.dart';
import 'package:kinder_world/core/theme/theme_extensions.dart';
import 'package:kinder_world/core/widgets/child_design_system.dart';
import 'package:kinder_world/core/widgets/child_header.dart';
import 'package:kinder_world/core/widgets/child_safe_ui.dart';
import 'package:kinder_world/core/providers/locale_provider.dart';
import 'package:kinder_world/core/utils/color_compat.dart';

class _QuickAction {
  const _QuickAction({
    required this.title,
    required this.color,
    required this.icon,
    required this.action,
  });

  final String title;
  final Color color;
  final IconData icon;
  final String action;
}

class AiBuddyScreen extends ConsumerStatefulWidget {
  const AiBuddyScreen({super.key});

  @override
  ConsumerState<AiBuddyScreen> createState() => _AiBuddyScreenState();
}

class _AiBuddyScreenState extends ConsumerState<AiBuddyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseGlow;

  final TextEditingController _textCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  late final VoiceTtsService _ttsService;
  final SpeechToText _stt = SpeechToText();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  int? _playingMessageId;
  bool _isListening = false;
  bool _sttAvailable = false;
  // Speech locales actually installed on the device. Hardcoding "ar_EG" makes
  // speech_to_text fall back silently to the device default (usually English)
  // when that exact locale is missing, which turns Arabic speech into garbled
  // Latin text. We resolve against this list instead.
  List<LocaleName> _sttLocales = const [];

  AiBuddyConversation? _conversation;
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;
  String? _unavailable;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _pulseScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _pulseGlow = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _ttsService = VoiceTtsService(
      network: ref.read(networkServiceProvider),
      secureStorage: ref.read(secureStorageProvider),
      logger: ref.read(loggerProvider),
    );
    _initTts();
    _initStt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConversation();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pulseCtrl.loopUnlessReduced(context, reverse: true);
  }

  void _initTts() {
    // Set completion/cancel handlers synchronously so they are ready before
    // the first speak() call, even while init() is still probing locales.
    _ttsService.setCompletionHandler(() {
      if (mounted) setState(() => _playingMessageId = null);
    });
    _ttsService.setCancelHandler(() {
      if (mounted) setState(() => _playingMessageId = null);
    });
    // init() configures TTS rates and probes Arabic locale availability.
    // It does not need to complete before speak() is called.
    _ttsService.init();
  }

  Future<void> _initStt() async {
    final available = await _stt.initialize(
      // No Bluetooth headset support: it would make the plugin ask the child
      // for BLUETOOTH_CONNECT, which the manifest no longer declares.
      options: [SpeechToText.androidNoBluetooth],
      onError: (error) {
        if (mounted) {
          setState(() => _isListening = false);
          ref.read(loggerProvider).w('STT error: ${error.errorMsg}');
        }
      },
    );
    if (available) {
      // Cache the device's installed speech locales so we can match the app
      // language to a locale that actually exists on this device.
      try {
        _sttLocales = await _stt.locales();
      } catch (_) {
        // Some platforms don't expose the locale list; we fall back to a
        // sensible default locale id in that case.
      }
    }
    if (mounted) setState(() => _sttAvailable = available);
  }

  /// Resolves [langCode] (e.g. "ar" or "en") to a speech locale id that is
  /// actually installed on this device. Prefers the regional variant we ship
  /// for, then any variant of the same language. Returns null when the device
  /// has no speech engine for that language at all — transcribing in that case
  /// produces garbled output, so the caller should warn instead of listening.
  String? _resolveSttLocaleId(String langCode) {
    final preferred = langCode == 'ar' ? 'ar_eg' : 'en_us';
    String norm(String id) => id.toLowerCase().replaceAll('-', '_');
    if (_sttLocales.isEmpty) {
      // Locale list is unknown on this platform; keep prior behaviour.
      return langCode == 'ar' ? 'ar_EG' : 'en_US';
    }
    String? fallback;
    for (final locale in _sttLocales) {
      final id = norm(locale.localeId);
      if (id == preferred) return locale.localeId;
      if (fallback == null &&
          (id == langCode || id.startsWith('${langCode}_'))) {
        fallback = locale.localeId;
      }
    }
    return fallback;
  }

  /// Opens the device's voice input settings so the user can install a
  /// missing speech-recognition language. Android exposes a real settings
  /// screen for this (`ACTION_VOICE_INPUT_SETTINGS`); iOS has no public deep
  /// link to Siri & Dictation, so we fall back to this app's own settings
  /// page, and web has no OS settings to open at all.
  Future<void> _openSttLanguageSettings() async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        const intent = AndroidIntent(
          action: 'android.settings.VOICE_INPUT_SETTINGS',
        );
        await intent.launch();
      } else if (!kIsWeb && Platform.isIOS) {
        await AppSettings.openAppSettings();
      }
    } catch (e) {
      ref.read(loggerProvider).w('Failed to open voice input settings: $e');
    }
  }

  /// Plays a short UI sound cue. Failure (e.g. missing asset) must never
  /// interrupt listening, so it is swallowed silently.
  Future<void> _playSfx(String assetPath) async {
    try {
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Sound cues are a nice-to-have; ignore playback failures.
    }
  }

  Future<void> _startListening() async {
    if (!_sttAvailable || _isListening) return;
    final langCode = ref.read(localeProvider).languageCode;
    final localeId = _resolveSttLocaleId(langCode);
    if (localeId == null) {
      // No speech engine for the app language is installed on this device.
      // Listening anyway would transcribe Arabic speech as garbled Latin text,
      // so we tell the child to type instead.
      ref
          .read(loggerProvider)
          .w('No STT locale for "$langCode" on device; available: '
              '${_sttLocales.map((l) => l.localeId).toList()}');
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.sttLanguageUnavailable),
            duration: const Duration(seconds: 5),
            behavior: SnackBarBehavior.floating,
            // Web has no OS-level voice settings to deep link to, so the
            // action would be a dead button there.
            action: kIsWeb
                ? null
                : SnackBarAction(
                    label: l10n.sttOpenLanguageSettings,
                    onPressed: _openSttLanguageSettings,
                  ),
          ),
        );
      }
      return;
    }
    // The web SpeechRecognition API assigns `recognition.lang` verbatim and
    // expects a BCP-47 tag with a hyphen ("ar-EG"). An underscore ("ar_EG")
    // is invalid, so the browser silently falls back to its default language
    // and transcribes Arabic speech as garbled English. Native engines use
    // the underscore form, so only rewrite on web.
    final effectiveLocaleId = kIsWeb ? localeId.replaceAll('_', '-') : localeId;
    await _ttsService.stop();
    await _playSfx('sounds/mic_start.wav');
    setState(() => _isListening = true);
    await _stt.listen(
      localeId: effectiveLocaleId,
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 5),
      // partialResults:false keeps the web recognizer non-continuous. With
      // continuous recognition the plugin re-emits and concatenates every
      // segment of the session ("notnot havingnot having..."); a single final
      // result avoids that duplication. We only act on finalResult anyway.
      listenOptions: SpeechListenOptions(partialResults: false),
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords.trim();
          setState(() => _isListening = false);
          if (text.isEmpty) {
            if (mounted) {
              final l10n = AppLocalizations.of(context)!;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.sttEmptyResult),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
            return;
          }
          _textCtrl.text = text;
          _sendMessage();
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await _stt.stop();
    await _playSfx('sounds/mic_stop.wav');
    if (mounted) setState(() => _isListening = false);
  }

  Future<void> _speakMessage(int messageId, String text) async {
    if (_playingMessageId == messageId) {
      await _ttsService.stop();
      setState(() => _playingMessageId = null);
      return;
    }
    await _ttsService.stop();
    // Strip markdown, emoji and repeated punctuation before speaking so the
    // engine reads natural prose instead of stumbling over "*", "!!!" etc.
    // Detect the language from the original text (emoji removal never changes
    // the Arabic/Latin balance, but markdown asterisks could).
    final cleanText = _cleanForTts(text);
    setState(() => _playingMessageId = messageId);
    // Match the voice to the language of the message itself, not the app
    // locale. The AI buddy can reply in Arabic or English regardless of the
    // UI language, and reading text with the wrong voice makes the audio
    // sound nothing like the written words.
    await _ttsService.speak(cleanText, isArabic: _isArabic(text));
  }

  /// Strips markdown, repeated punctuation, and emoji before passing text to
  /// the TTS engine so the voice sounds natural, not robotic.
  String _cleanForTts(String text) {
    return text
        // Remove markdown bold/italic/code markers.
        .replaceAll(RegExp(r'[*_`]'), '')
        // Collapse runs of exclamation/question marks (keep Arabic variant).
        .replaceAll(RegExp(r'!{2,}'), '!')
        .replaceAll(RegExp(r'\?{2,}'), '؟')
        // Remove emoji and pictographic symbols.
        .replaceAll(
          RegExp(
            r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE00}-\u{FEFF}]',
            unicode: true,
          ),
          '',
        )
        // Collapse the whitespace the removals may have left behind.
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  /// Returns true when [text] is predominantly Arabic, so we pick the right
  /// TTS voice for it.
  bool _isArabic(String text) {
    final arabic = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');
    final latin = RegExp(r'[A-Za-z]');
    final arabicCount = arabic.allMatches(text).length;
    final latinCount = latin.allMatches(text).length;
    return arabicCount >= latinCount && arabicCount > 0;
  }

  @override
  void dispose() {
    _ttsService.dispose();
    _stt.stop();
    _sfxPlayer.dispose();
    _pulseCtrl.dispose();
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  List<_QuickAction> _getQuickActions(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final theme = context.childTheme;
    return [
      _QuickAction(
        title: l10n.recommendLesson,
        color: theme.learning,
        icon: Icons.menu_book_rounded,
        action: 'recommend_lesson',
      ),
      _QuickAction(
        title: l10n.suggestGame,
        color: theme.skill,
        icon: Icons.games_rounded,
        action: 'suggest_game',
      ),
      _QuickAction(
        title: l10n.tellStory,
        color: theme.kindness,
        icon: Icons.auto_stories_rounded,
        action: 'tell_story',
      ),
      _QuickAction(
        title: l10n.funFact,
        color: theme.fun,
        icon: Icons.lightbulb_rounded,
        action: 'fun_fact',
      ),
      _QuickAction(
        title: l10n.motivation,
        color: theme.streak,
        icon: Icons.favorite_rounded,
        action: 'motivation',
      ),
    ];
  }

  Future<void> _loadConversation({bool forceNew = false}) async {
    final childId = int.tryParse(ref.read(aiBuddyCurrentChildIdProvider) ?? '');
    if (childId == null) {
      setState(() {
        _isLoading = false;
        _error = null;
        _unavailable =
            AppLocalizations.of(context)!.aiBuddyNoActiveChildSession;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _unavailable = null;
    });

    try {
      final service = ref.read(aiBuddyServiceProvider);
      final locale = ref.read(localeProvider).languageCode;
      final conversation = forceNew
          ? await service.startSession(
              childId: childId,
              forceNew: true,
              locale: locale,
            )
          : await service.getOrStartCurrentSession(
              childId: childId,
              locale: locale,
            );
      if (!mounted) return;
      setState(() {
        _conversation = conversation;
        _isLoading = false;
      });
      _scrollToBottom();
    } on AiBuddyUnavailableException catch (e) {
      if (!mounted) return;
      setState(() {
        _conversation = null;
        _isLoading = false;
        _unavailable = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _conversation = null;
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _sendMessage({
    String? contentOverride,
    String? quickAction,
  }) async {
    if (_isSending) return;
    final childId = int.tryParse(ref.read(aiBuddyCurrentChildIdProvider) ?? '');
    if (childId == null) {
      setState(() {
        _unavailable =
            AppLocalizations.of(context)!.aiBuddyNoActiveChildSession;
      });
      return;
    }

    final content = (contentOverride ?? _textCtrl.text).trim();
    if (content.isEmpty) return;

    var session = _conversation?.session;
    if (session == null) {
      await _loadConversation();
      session = _conversation?.session;
      if (session == null) {
        return;
      }
    }

    if (contentOverride == null) {
      _textCtrl.clear();
    }

    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      final result = await ref.read(aiBuddyServiceProvider).sendMessage(
            sessionId: session.id,
            childId: childId,
            content: content,
            quickAction: quickAction,
            clientMessageId:
                '${childId}_${DateTime.now().millisecondsSinceEpoch}',
            locale: ref.read(localeProvider).languageCode,
          );
      if (!mounted) return;
      final existingMessages = List<AiBuddyMessage>.from(
        _conversation?.messages ?? const [],
      );
      existingMessages
        ..add(result.userMessage)
        ..add(result.assistantMessage);
      setState(() {
        _conversation = AiBuddyConversation(
          session: result.session,
          messages: existingMessages,
          provider: result.provider,
        );
        _isSending = false;
      });
      _scrollToBottom();
      // Award coins once per day for using the AI buddy. This is a
      // best-effort side effect: it must never hide the message that was
      // already sent and rendered above if it fails (e.g. the gamification
      // Hive box isn't open yet), so it gets its own try/catch instead of
      // sharing the outer one that sets `_error` and replaces the chat view.
      try {
        final currentChild = ref.read(currentChildProvider);
        if (currentChild != null) {
          final today = DateTime.now();
          final dayKey = 'ai_buddy_${today.year}_${today.month}_${today.day}';
          final reward =
              await ref.read(gamificationStateProvider.notifier).recordActivity(
                    childId: currentChild.id,
                    type: ActivityType.aiBuddy,
                    category: 'educational',
                    awardXp: true,
                    activityId: dayKey,
                  );
          if (mounted && reward.xpAwarded > 0) {
            showXpGainPopup(context, xp: reward.xpAwarded);
          }
        }
      } catch (e) {
        ref.read(loggerProvider).w('AI buddy gamification reward failed: $e');
      }
    } on AiBuddyUnavailableException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _unavailable = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = e.toString();
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime? value) {
    if (value == null) return '';
    return DateFormat('h:mm a').format(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(colors, l10n),
            _buildQuickActions(context, colors, l10n),
            if (_conversation?.provider != null &&
                _conversation!.provider.isFallback)
              _buildProviderBanner(colors, _conversation!.provider, l10n),
            const Divider(height: 1),
            Expanded(child: _buildBody(colors, l10n)),
            _buildInputBar(colors, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme colors, AppLocalizations l10n) {
    final childTheme = context.childTheme;
    final textTheme = Theme.of(context).textTheme;
    final child = ref.watch(aiBuddyCurrentChildProvider);
    final provider = _conversation?.provider;
    final isFallback = provider?.isFallback ?? false;
    final isUnavailable = provider?.isUnavailable ?? false;
    final statusText = provider == null
        ? l10n.aiBuddyOnline
        : isUnavailable
            ? l10n.aiBuddyStatusUnavailable
            : isFallback
                ? l10n.aiBuddyStatusFallbackOnly
                : l10n.aiBuddyOnline;
    final statusColor = isUnavailable
        ? colors.error
        : isFallback
            ? colors.tertiary
            : childTheme.success;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValuesCompat(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChildHeader(
                compact: true,
                padding: EdgeInsets.zero,
                child: child,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (context, childWidget) => Transform.scale(
                  scale: _pulseScale.value,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          childTheme.buddyStart,
                          childTheme.buddyEnd,
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: childTheme.buddyStart
                              .withValuesCompat(alpha: _pulseGlow.value),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.smart_toy_rounded,
                          size: 30, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.aiBuddyName,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValuesCompat(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.circle, size: 7, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      child == null
                          ? (isFallback
                              ? l10n.aiBuddyFallbackSubtitle
                              : l10n.aiCompanionSubtitle)
                          : (isFallback
                              ? l10n.aiBuddyFallbackSubtitleFor(child.name)
                              : l10n.aiCompanionSubtitleWithName(child.name)),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.quickActions,
            style: textTheme.labelLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    ColorScheme colors,
    AppLocalizations l10n,
  ) {
    final actions = _getQuickActions(context, l10n);
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: SizedBox(
        height: 86,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: actions.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => InkWell(
            onTap: _isLoading || _isSending || _unavailable != null
                ? null
                : () => _sendMessage(
                      contentOverride: actions[i].title,
                      quickAction: actions[i].action,
                    ),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 90,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: actions[i].color.withValuesCompat(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: actions[i].color.withValuesCompat(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(actions[i].icon, color: actions[i].color, size: 24),
                  const SizedBox(height: 5),
                  Text(
                    actions[i].title,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: actions[i].color,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProviderBanner(
    ColorScheme colors,
    AiBuddyProviderStatus provider,
    AppLocalizations l10n,
  ) {
    final isFallback = provider.isFallback;
    final isUnavailable = provider.isUnavailable;
    final title = isUnavailable
        ? l10n.aiBuddyBannerUnavailableTitle
        : isFallback
            ? l10n.aiBuddyBannerFallbackTitle
            : l10n.aiBuddyBannerOnlineTitle;
    final description = provider.reason ??
        (isFallback
            ? l10n.aiBuddyBannerFallbackDescription
            : l10n.aiBuddyBannerOnlineDescription);
    final bannerColor = isUnavailable
        ? colors.errorContainer
        : colors.tertiaryContainer.withValuesCompat(alpha: 0.6);
    final bannerIconColor = isUnavailable ? colors.error : colors.tertiary;
    final bannerTextColor =
        isUnavailable ? colors.onErrorContainer : colors.onTertiaryContainer;

    return Container(
      width: double.infinity,
      color: bannerColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: bannerIconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$title. $description',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: bannerTextColor,
                    height: 1.35,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme colors, AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_unavailable != null) {
      return _StateCard(
        icon: Icons.cloud_off_rounded,
        title: l10n.aiBuddyUnavailableTitle,
        subtitle: _unavailable!,
        buttonLabel: l10n.retry,
        onPressed: _loadConversation,
      );
    }
    if (_error != null) {
      return _StateCard(
        icon: Icons.error_outline_rounded,
        title: l10n.error,
        subtitle: _error!,
        buttonLabel: l10n.retry,
        onPressed: _loadConversation,
      );
    }

    final conversation = _conversation;
    if (conversation == null || !conversation.hasSession) {
      return _StateCard(
        icon: Icons.chat_bubble_outline_rounded,
        title: l10n.aiBuddyNoConversationTitle,
        subtitle: l10n.aiBuddyNoConversationSubtitle,
        buttonLabel: l10n.aiBuddyStartSessionAction,
        onPressed: () => _loadConversation(forceNew: true),
      );
    }

    if (conversation.messages.isEmpty) {
      return _StateCard(
        icon: Icons.mark_chat_read_outlined,
        title: l10n.aiBuddyNoMessagesTitle,
        subtitle: l10n.aiBuddyNoMessagesSubtitle,
        buttonLabel: l10n.aiBuddyRefreshAction,
        onPressed: _loadConversation,
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: conversation.messages.length + (_isSending ? 1 : 0),
      itemBuilder: (_, i) {
        if (_isSending && i == conversation.messages.length) {
          return _TypingBubble(colors: colors);
        }
        final message = conversation.messages[i];
        return message.isUser
            ? _UserBubble(
                colors: colors,
                text: message.content,
                timeLabel: _formatTime(message.createdAt),
              )
            : _BuddyBubble(
                colors: colors,
                text: message.content,
                timeLabel: _formatTime(message.createdAt),
                isPlaying: _playingMessageId == message.id,
                onSpeak: () => _speakMessage(message.id, message.content),
              );
      },
    );
  }

  Widget _buildInputBar(ColorScheme colors, AppLocalizations l10n) {
    final childTheme = context.childTheme;
    final disabled = _isLoading || _isSending || _unavailable != null;
    final provider = _conversation?.provider;
    final isFallback = provider?.isFallback ?? false;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.outlineVariant.withValuesCompat(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: TextField(
                  controller: _textCtrl,
                  decoration: InputDecoration(
                    hintText: disabled
                        ? l10n.aiBuddyUnavailableHint
                        : isFallback
                            ? l10n.aiBuddySafeModeHint
                            : l10n.askKinderAnything,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  style: TextStyle(
                    fontSize: AppConstants.fontSize,
                    color: colors.onSurface,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                  enabled: !disabled,
                  minLines: 1,
                  maxLines: 4,
                ),
              ),
            ),
            if (_sttAvailable) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: disabled
                    ? null
                    : (_isListening ? _stopListening : _startListening),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isListening
                        ? Colors.red.withValuesCompat(alpha: 0.12)
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                    border: _isListening
                        ? Border.all(color: Colors.red, width: 2)
                        : null,
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 22,
                    color: _isListening
                        ? Colors.red
                        : disabled
                            ? colors.onSurfaceVariant
                                .withValuesCompat(alpha: 0.4)
                            : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 8),
            InkWell(
              onTap: disabled ? null : _sendMessage,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: disabled
                        ? [
                            colors.surfaceContainerHighest,
                            colors.surfaceContainerHighest,
                          ]
                        : [childTheme.buddyStart, childTheme.buddyEnd],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: disabled
                      ? const []
                      : [
                          BoxShadow(
                            color: childTheme.buddyStart
                                .withValuesCompat(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                ),
                child: Icon(
                  Icons.send_rounded,
                  color: disabled
                      ? colors.onSurfaceVariant
                      : childTheme.buddyStart.onColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuddyBubble extends StatelessWidget {
  const _BuddyBubble({
    required this.colors,
    required this.text,
    required this.timeLabel,
    required this.isPlaying,
    required this.onSpeak,
  });

  final ColorScheme colors;
  final String text;
  final String timeLabel;
  final bool isPlaying;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final childTheme = context.childTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsetsDirectional.only(end: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [childTheme.buddyStart, childTheme.buddyEnd],
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child:
                  Icon(Icons.smart_toy_rounded, size: 16, color: Colors.white),
            ),
          ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.68,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: AppConstants.fontSize,
                      color: colors.onSurface,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (timeLabel.isNotEmpty)
                        Text(
                          timeLabel,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onSpeak,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isPlaying
                                ? context.childTheme.buddyStart
                                    .withValuesCompat(alpha: 0.15)
                                : colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isPlaying
                                ? Icons.stop_rounded
                                : Icons.volume_up_rounded,
                            size: 16,
                            color: isPlaying
                                ? context.childTheme.buddyStart
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final childTheme = context.childTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsetsDirectional.only(end: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [childTheme.buddyStart, childTheme.buddyEnd],
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child:
                  Icon(Icons.smart_toy_rounded, size: 16, color: Colors.white),
            ),
          ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
              ),
              child: const TypingDotsIndicator(),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({
    required this.colors,
    required this.text,
    required this.timeLabel,
  });

  final ColorScheme colors;
  final String text;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.68,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary,
                    colors.primary.withValuesCompat(alpha: 0.8),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: AppConstants.fontSize,
                      color: colors.onPrimary,
                      height: 1.4,
                    ),
                  ),
                  if (timeLabel.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      timeLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                colors.onPrimary.withValuesCompat(alpha: 0.8),
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 30, color: colors.primary),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => onPressed(),
                    child: Text(buttonLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
