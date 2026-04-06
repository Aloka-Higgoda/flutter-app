import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/tasks_cubit.dart';

class TaskActivityScreen extends StatelessWidget {
  final TaskEntity task;

  const TaskActivityScreen({super.key, required this.task});

  void _completeTask(BuildContext context) async {
    // Show a quick loading state or immediately pop and call the cubit
    context.read<TasksCubit>().completeTask(task.id);
    Navigator.pop(context); // Go back to the tasks list
  }

  @override
  Widget build(BuildContext context) {
    return switch (task.type) {
      'vocabulary' => _VocabularyView(
        task: task,
        onComplete: () => _completeTask(context),
      ),
      'grammar' => _GrammarView(
        task: task,
        onComplete: () => _completeTask(context),
      ),
      'speaking' => _SpeakingView(
        task: task,
        onComplete: () => _completeTask(context),
      ),
      // Reading and Writing are configured as multi-choice quizzes in our DB seed
      'reading' || 'writing' || 'practice' => _PracticeView(
        task: task,
        onComplete: () => _completeTask(context),
      ),
      _ => _PracticeView(task: task, onComplete: () => _completeTask(context)),
    };
  }
}

// ─────────────────────────────────────────────
//  VOCABULARY VIEW
// ─────────────────────────────────────────────

class _VocabularyView extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onComplete;
  const _VocabularyView({required this.task, required this.onComplete});

  @override
  State<_VocabularyView> createState() => _VocabularyViewState();
}

class _VocabularyViewState extends State<_VocabularyView> {
  int _currentCard = 0;
  bool _showTranslation = false;
  int _learnedCount = 0;

  List<Map<String, dynamic>> get _words =>
      (widget.task.content['words'] as List?)?.cast<Map<String, dynamic>>() ??
      [];

  @override
  Widget build(BuildContext context) {
    final finished = _words.isEmpty || _currentCard >= _words.length;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.task.title,
          style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
        ),
      ),
      body: finished ? _finishView() : _cardView(),
    );
  }

  Widget _cardView() {
    final word = _words[_currentCard];
    return Column(
      children: [
        LinearProgressIndicator(
          value: (_currentCard + 1) / _words.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor: const AlwaysStoppedAnimation(AppColors.readingOrange),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Card ${_currentCard + 1} of ${_words.length}',
            style: AppTypography.labelSmall,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GestureDetector(
              onTap: () => setState(() => _showTranslation = !_showTranslation),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: _showTranslation ? AppColors.primaryGradient : null,
                  color: _showTranslation
                      ? null
                      : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_showTranslation
                                  ? AppColors.primary
                                  : AppColors.onSurface)
                              .withValues(alpha: 0.1),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      word['de'] ?? '',
                      style: AppTypography.headlineLarge.copyWith(
                        color: _showTranslation
                            ? Colors.white
                            : AppColors.onSurface,
                        fontSize: 32,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      word['hint'] ?? '',
                      style: AppTypography.bodySmall.copyWith(
                        color: _showTranslation
                            ? Colors.white70
                            : AppColors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_showTranslation) ...[
                      Container(
                        height: 1,
                        width: 60,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        word['en'] ?? '',
                        style: AppTypography.titleLarge.copyWith(
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '"${word['example'] ?? ''}"',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.white,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Tap to reveal translation',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _nextCard,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Skip'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _learnedCount++;
                      _nextCard();
                    },
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('I Know This'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _nextCard() {
    setState(() {
      _currentCard++;
      _showTranslation = false;
    });
  }

  Widget _finishView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.progressGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 24),
          Text('Vocabulary Practiced! 🎉', style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          Text(
            '$_learnedCount of ${_words.length} words learned',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child: Text('Complete Task (+${widget.task.xpReward} XP)'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  GRAMMAR VIEW
// ─────────────────────────────────────────────

class _GrammarView extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onComplete;
  const _GrammarView({required this.task, required this.onComplete});

  @override
  State<_GrammarView> createState() => _GrammarViewState();
}

class _GrammarViewState extends State<_GrammarView> {
  int _exerciseIndex = 0;
  int _correctCount = 0;
  String? _selected;
  bool _showExercises = false;

  Map<String, dynamic> get _content => widget.task.content;
  List<Map<String, dynamic>> get _exercises =>
      (_content['exercises'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  List<Map<String, dynamic>> get _examples =>
      (_content['examples'] as List?)?.cast<Map<String, dynamic>>() ?? [];

  @override
  Widget build(BuildContext context) {
    if (_content.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.task.title)),
        body: const Center(child: Text('No content found for task.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.task.title,
          style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
        ),
      ),
      body: _showExercises ? _exerciseView() : _explanationView(),
    );
  }

  Widget _explanationView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.rule_rounded, color: Colors.white, size: 28),
                const SizedBox(height: 12),
                Text(
                  _content['rule'] ?? 'Grammar Rule',
                  style: AppTypography.titleLarge.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _content['explanation'] ?? '',
              style: AppTypography.bodyMedium.copyWith(height: 1.8),
            ),
          ),
          const SizedBox(height: 24),
          if (_examples.isNotEmpty) ...[
            Text(
              'Examples',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            ..._examples.map(
              (ex) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.writingBlue.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.writingBlue.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex['de'] ?? '',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.writingBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ex['en'] ?? '',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 32),
          if (_exercises.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _showExercises = true),
                icon: const Icon(Icons.quiz_rounded, size: 18),
                label: Text('Practice Exercises (${_exercises.length})'),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onComplete,
                child: Text('Complete Task (+${widget.task.xpReward} XP)'),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _exerciseView() {
    if (_exerciseIndex >= _exercises.length) {
      return _exerciseResult();
    }

    final ex = _exercises[_exerciseIndex];
    final options = (ex['options'] as List?)?.cast<String>() ?? [];
    final correct = ex['answer'];

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_exerciseIndex + 1) / _exercises.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor: const AlwaysStoppedAnimation(AppColors.listeningPurple),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Exercise ${_exerciseIndex + 1} of ${_exercises.length}',
                  style: AppTypography.labelSmall,
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    ex['prompt'] ?? '',
                    style: AppTypography.titleMedium.copyWith(height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                ...options.map(
                  (o) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _selected == null
                            ? () {
                                setState(() {
                                  _selected = o;
                                  if (o == correct) _correctCount++;
                                });
                              }
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          side: BorderSide(
                            color: _selected == o
                                ? (o == correct
                                      ? AppColors.onTertiaryContainer
                                      : AppColors.error)
                                : (_selected != null && o == correct)
                                ? AppColors.onTertiaryContainer
                                : AppColors.outlineVariant,
                            width:
                                (_selected == o ||
                                    (_selected != null && o == correct))
                                ? 2
                                : 1,
                          ),
                          backgroundColor: _selected == o
                              ? (o == correct
                                    ? AppColors.onTertiaryContainer.withValues(
                                        alpha: 0.08,
                                      )
                                    : AppColors.error.withValues(alpha: 0.08))
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(o),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected != null
                    ? () {
                        setState(() {
                          _exerciseIndex++;
                          _selected = null;
                        });
                      }
                    : null,
                child: Text(
                  _exerciseIndex < _exercises.length - 1
                      ? 'Next Exercise'
                      : 'See Results',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _exerciseResult() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.progressGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$_correctCount/${_exercises.length}',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Task Complete!', style: AppTypography.titleLarge),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child: Text('Mark Done (+${widget.task.xpReward} XP)'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRACTICE VIEW (Reading / Writing)
// ─────────────────────────────────────────────

class _PracticeView extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onComplete;
  const _PracticeView({required this.task, required this.onComplete});

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView> {
  int _qIndex = 0;
  int _score = 0;
  String? _selected;

  List<Map<String, dynamic>> get _questions =>
      (widget.task.content['questions'] as List?)
          ?.cast<Map<String, dynamic>>() ??
      [];

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.task.title)),
        body: const Center(child: Text('No content found for task.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.task.title,
          style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
        ),
      ),
      body: _qIndex >= _questions.length ? _resultView() : _questionView(),
    );
  }

  Widget _questionView() {
    final q = _questions[_qIndex];
    final options = (q['options'] as List?)?.cast<String>() ?? [];
    final correct = q['answer'];
    final String? imageUrl = q['image_url'] as String?;

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_qIndex + 1) / _questions.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor: const AlwaysStoppedAnimation(AppColors.readingOrange),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    '${_qIndex + 1} of ${_questions.length}',
                    style: AppTypography.labelSmall,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Image (if available) ──
                if (imageUrl != null && imageUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 210,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          width: double.infinity,
                          height: 210,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (_, _, e) => Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_rounded,
                            size: 40,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'Look at the picture carefully',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // ── Prompt ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    q['prompt'] ?? '',
                    style: AppTypography.titleMedium.copyWith(height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),

                // ── Answer Options ──
                ...options.map(
                  (o) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _selected == null
                            ? () {
                                setState(() {
                                  _selected = o;
                                  if (o == correct) _score++;
                                });
                              }
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          side: BorderSide(
                            color: _selected == o
                                ? (o == correct
                                      ? AppColors.onTertiaryContainer
                                      : AppColors.error)
                                : (_selected != null && o == correct)
                                ? AppColors.onTertiaryContainer
                                : AppColors.outlineVariant,
                            width: _selected == o ? 2 : 1,
                          ),
                          backgroundColor: _selected == o
                              ? (o == correct
                                    ? AppColors.onTertiaryContainer.withValues(
                                        alpha: 0.10,
                                      )
                                    : AppColors.error.withValues(alpha: 0.10))
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(o)),
                            if (_selected != null)
                              Icon(
                                o == correct
                                    ? Icons.check_circle_rounded
                                    : (_selected == o
                                          ? Icons.cancel_rounded
                                          : null),
                                size: 18,
                                color: o == correct
                                    ? AppColors.onTertiaryContainer
                                    : AppColors.error,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected != null
                    ? () => setState(() {
                        _qIndex++;
                        _selected = null;
                      })
                    : null,
                child: Text(
                  _qIndex < _questions.length - 1 ? 'Next' : 'Finish',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.progressGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$_score/${_questions.length}',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Task Complete!', style: AppTypography.titleLarge),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child: Text('Claim +${widget.task.xpReward} XP'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SPEAKING VIEW  (uses speech_to_text)
// ─────────────────────────────────────────────

enum _MicState { idle, listening, done }

class _SpeakingView extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onComplete;
  const _SpeakingView({required this.task, required this.onComplete});

  @override
  State<_SpeakingView> createState() => _SpeakingViewState();
}

class _SpeakingViewState extends State<_SpeakingView>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  int _phraseIndex = 0;
  _MicState _micState = _MicState.idle;
  String _heard = '';
  bool? _correct;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  List<Map<String, dynamic>> get _phrases =>
      (widget.task.content['phrases'] as List?)?.cast<Map<String, dynamic>>() ??
      [];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _pulseAnim = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission required to speak.'),
          ),
        );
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
      partialResults: true,
    );
  }

  void _stopAndGrade() {
    if (_micState != _MicState.listening) return;
    _speech.stop();
    _pulseCtrl.stop();
    _pulseCtrl.reset();
    final expected = (_phrases[_phraseIndex]['de'] ?? '') as String;
    final ok = _fuzzyMatch(_heard, expected);
    setState(() {
      _micState = _MicState.done;
      _correct = ok;
    });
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

  void _next() {
    if (_phraseIndex < _phrases.length - 1) {
      setState(() {
        _phraseIndex++;
        _micState = _MicState.idle;
        _heard = '';
        _correct = null;
      });
    } else {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_phrases.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D1B2A),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            widget.task.title,
            style: AppTypography.titleMedium.copyWith(color: Colors.white),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mic_off_rounded,
                size: 56,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'No phrases found for this task.',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white54),
              ),
            ],
          ),
        ),
      );
    }

    final phrase = _phrases[_phraseIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.task.title,
          style: AppTypography.titleMedium.copyWith(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Progress
          LinearProgressIndicator(
            value: (_phraseIndex + 1) / _phrases.length,
            minHeight: 4,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation(AppColors.speakingTeal),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    '${_phraseIndex + 1} of ${_phrases.length}',
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Phrase card ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.speakingTeal.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.volume_up_rounded,
                          color: AppColors.speakingTeal,
                          size: 26,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          phrase['de'] ?? '',
                          style: AppTypography.headlineMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          phrase['en'] ?? '',
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white60,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if ((phrase['hint'] ?? '').isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.speakingTeal.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '🔊 ${phrase['hint']}',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.speakingTeal,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Mic / result area ──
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
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _micState == _MicState.listening
                                  ? [
                                      AppColors.speakingTeal,
                                      const Color(0xFF0096C7),
                                    ]
                                  : [
                                      AppColors.primary,
                                      const Color(0xFF7C3AED),
                                    ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (_micState == _MicState.listening
                                            ? AppColors.speakingTeal
                                            : AppColors.primary)
                                        .withValues(alpha: 0.5),
                                blurRadius: 28,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            _micState == _MicState.listening
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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
                      const SizedBox(height: 10),
                      Text(
                        '"$_heard"',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white38,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (_micState == _MicState.listening) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _stopAndGrade,
                        child: Text(
                          'Done Speaking',
                          style: TextStyle(color: AppColors.speakingTeal),
                        ),
                      ),
                    ],
                  ] else ...[
                    // ── Feedback ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color:
                            (_correct == true
                                    ? AppColors.onTertiaryContainer
                                    : AppColors.error)
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              (_correct == true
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
                            size: 34,
                          ),
                          const SizedBox(height: 6),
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
                            const SizedBox(height: 5),
                            Text(
                              'You said: "$_heard"',
                              style: AppTypography.bodySmall.copyWith(
                                color: Colors.white54,
                                fontStyle: FontStyle.italic,
                              ),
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
                                color: AppColors.speakingTeal,
                              ),
                              foregroundColor: AppColors.speakingTeal,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 18),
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
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _phraseIndex < _phrases.length - 1
                                  ? 'Next'
                                  : 'Complete (+${widget.task.xpReward} XP)',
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
      ),
    );
  }
}
