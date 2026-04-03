import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../cubit/quiz_cubit.dart';

/// Interactive Quiz screen — wired to QuizCubit.
class QuizScreen extends StatelessWidget {
  final String quizType;
  const QuizScreen({super.key, required this.quizType});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          QuizCubit(getIt<QuizRepository>())..loadQuiz(quizType),
      child: _QuizView(quizType: quizType),
    );
  }
}

class _QuizView extends StatelessWidget {
  final String quizType;
  const _QuizView({required this.quizType});

  String get _typeLabel => switch (quizType) {
        'speaking' => 'Sprechen',
        'reading' => 'Lesen',
        'writing' => 'Schreiben',
        'listening' => 'Hören',
        _ => 'Quiz',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_typeLabel,
            style:
                AppTypography.titleMedium.copyWith(color: AppColors.primary)),
      ),
      body: BlocConsumer<QuizCubit, QuizState>(
        listener: (context, state) {
          if (state is QuizCompleted) {
            _showCompletionDialog(context, state);
          }
        },
        builder: (context, state) {
          if (state is QuizLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is QuizError) {
            return Center(child: Text(state.message));
          }
          if (state is QuizInProgress) {
            return _buildQuiz(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildQuiz(BuildContext context, QuizInProgress state) {
    final q = state.questions[state.currentIndex];
    return Column(
      children: [
        // Progress
        LinearProgressIndicator(
          value: (state.currentIndex + 1) / state.questions.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor:
              const AlwaysStoppedAnimation(AppColors.onTertiaryContainer),
        ),
        // Question counter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Question ${state.currentIndex + 1} of ${state.questions.length}',
                  style: AppTypography.labelSmall),
              Text('+${state.totalXpEarned} XP',
                  style: AppTypography.labelSmall.copyWith(
                      color: AppColors.onTertiaryContainer,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Prompt
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                          q.type == 'speaking'
                              ? 'Listen and repeat the phrase clearly.'
                              : q.type == 'writing'
                                  ? 'Write your answer below.'
                                  : 'Select the correct answer.',
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.onSurfaceVariant)),
                      const SizedBox(height: 20),
                      Text(q.prompt,
                          style: AppTypography.headlineSmall
                              .copyWith(color: AppColors.primary),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      if (q.translation != null)
                        Text(q.translation!,
                            style: AppTypography.bodyMedium
                                .copyWith(color: AppColors.onSurfaceVariant),
                            textAlign: TextAlign.center),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Answer area
                if (q.type == 'speaking')
                  QuizSpeakingArea(
                    state: state,
                    expectedAnswer: q.correctAnswer ?? '',
                  )
                else if (q.options != null && q.options!.isNotEmpty)
                  _optionsArea(context, state, q.options!),
                if (q.type == 'writing') _writingArea(context),

                const SizedBox(height: 24),
                if (q.tip != null) _tipCard(q.tip!),
                if (state.isCorrect != null) _resultCard(state),
              ],
            ),
          ),
        ),
        // Bottom action
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.read<QuizCubit>().nextQuestion(),
                child: Text(
                    state.currentIndex < state.questions.length - 1
                        ? 'Next Question'
                        : 'Finish Quiz'),
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _optionsArea(
      BuildContext context, QuizInProgress state, List<String> options) {
    return Column(
      children: options
          .map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: state.selectedAnswer == null
                        ? () => context.read<QuizCubit>().submitAnswer(o)
                        : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      side: BorderSide(
                        color: state.selectedAnswer == o
                            ? (state.isCorrect == true
                                ? AppColors.onTertiaryContainer
                                : AppColors.error)
                            : AppColors.outlineVariant,
                        width: state.selectedAnswer == o ? 2 : 1,
                      ),
                      backgroundColor: state.selectedAnswer == o
                          ? (state.isCorrect == true
                              ? AppColors.onTertiaryContainer
                                  .withValues(alpha: 0.08)
                              : AppColors.error.withValues(alpha: 0.08))
                          : null,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(o),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _writingArea(BuildContext context) {
    return TextField(
      maxLines: 4,
      decoration: InputDecoration(
        hintText: 'Write your answer here...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: (v) {
        if (v.length > 3) {
          context.read<QuizCubit>().submitAnswer(v);
        }
      },
    );
  }

  Widget _tipCard(String tip) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.onTertiaryContainer.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded,
              color: AppColors.onTertiaryContainer, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Scholar's Tip",
                    style: AppTypography.labelMedium
                        .copyWith(color: AppColors.onTertiaryContainer)),
                const SizedBox(height: 4),
                Text(tip,
                    style: AppTypography.bodySmall.copyWith(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(QuizInProgress state) {
    final correct = state.isCorrect == true;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: correct
            ? AppColors.tertiary.withValues(alpha: 0.08)
            : AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
              correct
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: correct
                  ? AppColors.onTertiaryContainer
                  : AppColors.error,
              size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(correct ? 'Ausgezeichnet!' : 'Not quite right',
                    style: AppTypography.titleSmall.copyWith(
                        color: correct
                            ? AppColors.onTertiaryContainer
                            : AppColors.error)),
                Text(
                    correct
                        ? 'You\'ve earned +${state.questions[state.currentIndex].xpReward} XP.'
                        : 'Review and try again next time.',
                    style: AppTypography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(BuildContext context, QuizCompleted state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Quiz Complete! 🎉',
            style: AppTypography.titleLarge, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                '${state.totalScore}/${state.totalQuestions} correct',
                style: AppTypography.headlineMedium
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 8),
            Text('+${state.totalXpEarned} XP earned',
                style: AppTypography.titleSmall.copyWith(
                    color: AppColors.onTertiaryContainer)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // dialog
                Navigator.pop(context); // quiz screen
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  QUIZ SPEAKING AREA
// ─────────────────────────────────────────────
class QuizSpeakingArea extends StatefulWidget {
  final QuizInProgress state;
  final String expectedAnswer;

  const QuizSpeakingArea({super.key, required this.state, required this.expectedAnswer});

  @override
  State<QuizSpeakingArea> createState() => _QuizSpeakingAreaState();
}

enum _QuizMicState { idle, listening, done }

class _QuizSpeakingAreaState extends State<QuizSpeakingArea>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  _QuizMicState _micState = _QuizMicState.idle;
  String _heard = '';

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 750));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') _stopAndGrade();
      },
      onError: (_) => setState(() => _micState = _QuizMicState.idle),
    );
    if (mounted) setState(() => _initialized = ok);
  }

  Future<void> _startListening() async {
    if (!_initialized) return;
    if (widget.state.selectedAnswer != null) return;

    final status = await Permission.microphone.request();
    if (!status.isGranted) return;

    setState(() {
      _micState = _QuizMicState.listening;
      _heard = '';
    });
    _pulseCtrl.repeat(reverse: true);
    await _speech.listen(
      onResult: (SpeechRecognitionResult r) =>
          setState(() => _heard = r.recognizedWords),
      localeId: 'de_DE',
      listenFor: const Duration(seconds: 7),
      pauseFor: const Duration(seconds: 2),
      partialResults: true,
    );
  }

  void _stopAndGrade() {
    if (_micState != _QuizMicState.listening) return;
    _speech.stop();
    _pulseCtrl.stop();
    _pulseCtrl.reset();
    setState(() => _micState = _QuizMicState.done);

    final ok = _fuzzyMatch(_heard, widget.expectedAnswer);
    if (ok) {
      // Correct! Submit the expected answer so the exact quiz logic registers it right
      context.read<QuizCubit>().submitAnswer(widget.expectedAnswer);
    } else {
      // Incorrect, submit what they said to register an incorrect answer
      context.read<QuizCubit>().submitAnswer(_heard.isEmpty ? '[silence]' : _heard);
    }
  }

  bool _fuzzyMatch(String heard, String expected) {
    Set<String> words(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toSet();
    final exp = words(expected);
    if (exp.isEmpty) return false;
    return words(heard).intersection(exp).length / exp.length >= 0.5;
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasAnswered = widget.state.selectedAnswer != null;
    final isListening = _micState == _QuizMicState.listening;

    return Column(
      children: [
        Text(
          hasAnswered && widget.state.isCorrect == true
              ? 'Ausgezeichnet!'
              : hasAnswered
                  ? 'Nicht ganz richtig'
                  : 'Your Pronunciation',
          style: AppTypography.labelMedium.copyWith(
            color: hasAnswered
                ? (widget.state.isCorrect == true ? AppColors.onTertiaryContainer : AppColors.error)
                : AppColors.outline,
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: !hasAnswered && !isListening ? _startListening : null,
          child: ScaleTransition(
            scale: isListening ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isListening
                      ? [AppColors.speakingTeal, const Color(0xFF0096C7)]
                      : AppColors.primaryGradient.colors,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isListening ? AppColors.speakingTeal : AppColors.primary)
                        .withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                  hasAnswered
                      ? (widget.state.isCorrect == true ? Icons.check_rounded : Icons.close_rounded)
                      : (isListening ? Icons.mic_rounded : Icons.mic_none_rounded),
                  color: Colors.white,
                  size: 36),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (isListening)
          Text('Listening...', style: AppTypography.labelSmall.copyWith(color: AppColors.speakingTeal))
        else if (hasAnswered)
           if (_heard.isNotEmpty)
             Text('You said: "$_heard"', style: AppTypography.bodySmall)
           else
             Text('Done', style: AppTypography.labelSmall)
        else
          Text('Tap to Record', style: AppTypography.labelSmall),
      ],
    );
  }
}
