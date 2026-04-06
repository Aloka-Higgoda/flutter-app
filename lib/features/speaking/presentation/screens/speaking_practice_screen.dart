import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

// ── Phrases for standalone Sprechen practice ──────────────────────────────
const List<Map<String, String>> _kPhrases = [
  {
    'de': 'Guten Morgen!',
    'en': 'Good morning!',
    'hint': 'GOO-ten MOR-gen',
  },
  {
    'de': 'Wie heißen Sie?',
    'en': 'What is your name?',
    'hint': 'VEE HY-sen ZEE',
  },
  {
    'de': 'Ich lerne Deutsch.',
    'en': 'I am learning German.',
    'hint': 'IKH LEHR-nuh DOYCH',
  },
  {
    'de': 'Das Buch ist neu.',
    'en': 'The book is new.',
    'hint': 'DAS BOOKH ist NOY',
  },
  {
    'de': 'Ich verstehe nicht.',
    'en': 'I do not understand.',
    'hint': 'IKH fer-SHTAY-uh NIKHT',
  },
];

enum _MicState { idle, listening, done }

/// Standalone Sprechen (Speaking) practice screen launched from the dashboard.
class SpeakingPracticeScreen extends StatefulWidget {
  const SpeakingPracticeScreen({super.key});

  @override
  State<SpeakingPracticeScreen> createState() =>
      _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  int _phraseIndex = 0;
  _MicState _micState = _MicState.idle;
  String _heard = '';
  bool? _correct;
  int _score = 0;
  bool _finished = false;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 750));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.16).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') _stopAndGrade();
      },
      onError: (_) => setState(() => _micState = _MicState.idle),
    );
    if (mounted) setState(() => _initialized = ok);
  }

  Future<void> _startListening() async {
    if (!_initialized) return;
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Microphone permission is required to speak.'),
        ));
      }
      return;
    }
    setState(() {
      _micState = _MicState.listening;
      _heard = '';
      _correct = null;
    });
    _pulseCtrl.repeat(reverse: true);
    await _speech.listen(
      onResult: (SpeechRecognitionResult r) =>
          setState(() => _heard = r.recognizedWords),
      localeId: 'de_DE',
      listenFor: const Duration(seconds: 7),
      pauseFor: const Duration(seconds: 2),
      listenOptions: SpeechListenOptions(partialResults: true),
    );
  }

  void _stopAndGrade() {
    if (_micState != _MicState.listening) return;
    _speech.stop();
    _pulseCtrl.stop();
    _pulseCtrl.reset();
    final expected = _kPhrases[_phraseIndex]['de']!;
    final ok = _fuzzyMatch(_heard, expected);
    setState(() {
      _micState = _MicState.done;
      _correct = ok;
      if (ok) _score++;
    });
  }

  /// Returns true when ≥50 % of the expected words appear in heard.
  bool _fuzzyMatch(String heard, String expected) {
    Set<String> words(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toSet();
    final exp = words(expected);
    if (exp.isEmpty) return false;
    final overlap = words(heard).intersection(exp).length;
    return overlap / exp.length >= 0.5;
  }

  void _next() {
    if (_phraseIndex < _kPhrases.length - 1) {
      setState(() {
        _phraseIndex++;
        _micState = _MicState.idle;
        _heard = '';
        _correct = null;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  void _reset() => setState(() {
        _phraseIndex = 0;
        _micState = _MicState.idle;
        _heard = '';
        _correct = null;
        _score = 0;
        _finished = false;
      });

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Sprechen Üben',
            style:
                AppTypography.titleMedium.copyWith(color: Colors.white)),
      ),
      body: _finished ? _resultView() : _practiceView(),
    );
  }

  // ── Practice view ──────────────────────────────
  Widget _practiceView() {
    final phrase = _kPhrases[_phraseIndex];
    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (_phraseIndex + 1) / _kPhrases.length,
          minHeight: 4,
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          valueColor:
              const AlwaysStoppedAnimation(AppColors.speakingTeal),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Text(
                  '${_phraseIndex + 1} of ${_kPhrases.length}',
                  style: AppTypography.labelSmall
                      .copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 20),

                // ── Phrase card ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.speakingTeal
                            .withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.volume_up_rounded,
                          color: AppColors.speakingTeal, size: 28),
                      const SizedBox(height: 16),
                      Text(phrase['de']!,
                          style: AppTypography.headlineMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(phrase['en']!,
                          style: AppTypography.bodyMedium
                              .copyWith(color: Colors.white60),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.speakingTeal
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '🔊 ${phrase['hint']!}',
                          style: AppTypography.labelMedium.copyWith(
                              color: AppColors.speakingTeal,
                              letterSpacing: 1.2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // ── Mic area ──
                if (_micState != _MicState.done) ...[
                  GestureDetector(
                    onTap: _micState == _MicState.idle
                        ? _startListening
                        : null,
                    child: ScaleTransition(
                      scale: _micState == _MicState.listening
                          ? _pulseAnim
                          : const AlwaysStoppedAnimation(1.0),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _micState == _MicState.listening
                                ? [
                                    AppColors.speakingTeal,
                                    const Color(0xFF0096C7)
                                  ]
                                : [
                                    AppColors.primary,
                                    const Color(0xFF7C3AED)
                                  ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_micState == _MicState.listening
                                      ? AppColors.speakingTeal
                                      : AppColors.primary)
                                  .withValues(alpha: 0.5),
                              blurRadius: 30,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          _micState == _MicState.listening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _micState == _MicState.listening
                        ? 'Listening… speak now!'
                        : 'Tap the mic to speak',
                    style: AppTypography.bodyMedium.copyWith(
                      color: _micState == _MicState.listening
                          ? AppColors.speakingTeal
                          : Colors.white54,
                    ),
                  ),
                  if (_micState == _MicState.listening &&
                      _heard.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      '"$_heard"',
                      style: AppTypography.bodySmall.copyWith(
                          color: Colors.white38,
                          fontStyle: FontStyle.italic),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (_micState == _MicState.listening) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _stopAndGrade,
                      child: Text('Done Speaking',
                          style: TextStyle(
                              color: AppColors.speakingTeal)),
                    ),
                  ],
                ] else ...[
                  // ── Result card ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: (_correct == true
                              ? AppColors.onTertiaryContainer
                              : AppColors.error)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (_correct == true
                                ? AppColors.onTertiaryContainer
                                : AppColors.error)
                            .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _correct == true
                              ? Icons.check_circle_rounded
                              : Icons.replay_rounded,
                          color: _correct == true
                              ? AppColors.onTertiaryContainer
                              : AppColors.error,
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _correct == true
                              ? 'Ausgezeichnet! 🎉'
                              : 'Nicht ganz richtig — try again!',
                          style: AppTypography.titleSmall.copyWith(
                            color: _correct == true
                                ? AppColors.onTertiaryContainer
                                : AppColors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (_heard.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'You said: "$_heard"',
                            style: AppTypography.bodySmall.copyWith(
                                color: Colors.white54,
                                fontStyle: FontStyle.italic),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _micState = _MicState.idle;
                            _heard = '';
                            _correct = null;
                          }),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: AppColors.speakingTeal),
                            foregroundColor: AppColors.speakingTeal,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.replay_rounded,
                              size: 18),
                          label: const Text('Retry'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.speakingTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12)),
                          ),
                          child: Text(
                            _phraseIndex < _kPhrases.length - 1
                                ? 'Next'
                                : 'Finish',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Result / Score view ───────────────────────
  Widget _resultView() {
    final stars = _score == _kPhrases.length
        ? 3
        : _score >= (_kPhrases.length * 0.6).ceil()
            ? 2
            : 1;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            List.generate(3, (i) => i < stars ? '⭐' : '☆').join('  '),
            style: const TextStyle(fontSize: 42),
          ),
          const SizedBox(height: 28),
          Text('Übung abgeschlossen!',
              style: AppTypography.headlineSmall
                  .copyWith(color: Colors.white),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            '$_score of ${_kPhrases.length} phrases correct',
            style: AppTypography.bodyMedium
                .copyWith(color: Colors.white60),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.speakingTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Back to Dashboard'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _reset,
            style: TextButton.styleFrom(
                foregroundColor: AppColors.speakingTeal),
            child: const Text('Practice Again'),
          ),
        ],
      ),
    );
  }
}
