import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/repositories/lessons_repository.dart';
import '../../domain/entities/lesson.dart';

/// Unified Lesson Screen — routes to vocabulary, grammar, or practice view.
class LessonScreen extends StatefulWidget {
  final String lessonId;
  const LessonScreen({super.key, required this.lessonId});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Lesson? _lesson;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final res = await Supabase.instance.client
          .from('lessons')
          .select()
          .eq('id', widget.lessonId)
          .maybeSingle();
      if (res != null) {
        setState(() {
          _lesson = Lesson.fromMap(res);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _complete() async {
    try {
      await getIt<LessonsRepository>().completeLesson(widget.lessonId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '✅ Lesson completed! +${_lesson?.xpReward ?? 0} XP'),
            backgroundColor: AppColors.onTertiaryContainer,
          ),
        );
        Navigator.pop(context, true); // return true to trigger refresh
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }
    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: Text('Lesson not found')),
      );
    }
    return switch (_lesson!.type) {
      'vocabulary' => _VocabularyView(lesson: _lesson!, onComplete: _complete),
      'grammar' => _GrammarView(lesson: _lesson!, onComplete: _complete),
      'practice' => _PracticeView(lesson: _lesson!, onComplete: _complete),
      _ => _ReviewView(lesson: _lesson!, onComplete: _complete),
    };
  }
}

// ─────────────────────────────────────────────
//  VOCABULARY VIEW (Flashcards)
// ─────────────────────────────────────────────

class _VocabularyView extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onComplete;
  const _VocabularyView({required this.lesson, required this.onComplete});

  @override
  State<_VocabularyView> createState() => _VocabularyViewState();
}

class _VocabularyViewState extends State<_VocabularyView> {
  int _currentCard = 0;
  bool _showTranslation = false;
  int _learnedCount = 0;

  List<Map<String, dynamic>> get _words =>
      (widget.lesson.content['words'] as List?)
          ?.cast<Map<String, dynamic>>() ??
      [];

  @override
  Widget build(BuildContext context) {
    final finished = _currentCard >= _words.length;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.lesson.title,
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
      ),
      body: finished ? _finishView() : _cardView(),
    );
  }

  Widget _cardView() {
    final word = _words[_currentCard];
    return Column(
      children: [
        // Progress
        LinearProgressIndicator(
          value: (_currentCard + 1) / _words.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor:
              const AlwaysStoppedAnimation(AppColors.readingOrange),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
              'Card ${_currentCard + 1} of ${_words.length}',
              style: AppTypography.labelSmall),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GestureDetector(
              onTap: () =>
                  setState(() => _showTranslation = !_showTranslation),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: _showTranslation
                      ? AppColors.primaryGradient
                      : null,
                  color: _showTranslation
                      ? null
                      : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: (_showTranslation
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
                    Text(word['hint'] ?? '',
                        style: AppTypography.bodySmall.copyWith(
                          color: _showTranslation
                              ? Colors.white70
                              : AppColors.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        )),
                    const SizedBox(height: 24),
                    if (_showTranslation) ...[
                      Container(
                        height: 1,
                        width: 60,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 24),
                      Text(word['en'] ?? '',
                          style: AppTypography.titleLarge
                              .copyWith(color: Colors.white),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('"${word['example'] ?? ''}"',
                            style: AppTypography.bodySmall.copyWith(
                                color: Colors.white, height: 1.5),
                            textAlign: TextAlign.center),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text('Tap to reveal translation',
                            style: AppTypography.labelSmall
                                .copyWith(color: AppColors.primary)),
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
                          borderRadius: BorderRadius.circular(14)),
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
                          borderRadius: BorderRadius.circular(14)),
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
            child: const Icon(Icons.celebration_rounded,
                color: Colors.white, size: 36),
          ),
          const SizedBox(height: 24),
          Text('Vocabulary Complete! 🎉',
              style: AppTypography.headlineSmall),
          const SizedBox(height: 8),
          Text('$_learnedCount of ${_words.length} words learned',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child:
                  Text('Complete Lesson (+${widget.lesson.xpReward} XP)'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  GRAMMAR VIEW (Explanation + Exercises)
// ─────────────────────────────────────────────

class _GrammarView extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onComplete;
  const _GrammarView({required this.lesson, required this.onComplete});

  @override
  State<_GrammarView> createState() => _GrammarViewState();
}

class _GrammarViewState extends State<_GrammarView> {
  int _exerciseIndex = 0;
  int _correctCount = 0;
  String? _selected;
  bool _showExercises = false;

  Map<String, dynamic> get _content => widget.lesson.content;
  List<Map<String, dynamic>> get _exercises =>
      (_content['exercises'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  List<Map<String, dynamic>> get _examples =>
      (_content['examples'] as List?)?.cast<Map<String, dynamic>>() ?? [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.lesson.title,
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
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
          // Rule title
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
                const Icon(Icons.rule_rounded,
                    color: Colors.white, size: 28),
                const SizedBox(height: 12),
                Text(_content['rule'] ?? '',
                    style: AppTypography.titleLarge
                        .copyWith(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Explanation
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_content['explanation'] ?? '',
                style: AppTypography.bodyMedium
                    .copyWith(height: 1.8)),
          ),
          const SizedBox(height: 24),

          // Examples
          if (_examples.isNotEmpty) ...[
            Text('Examples',
                style: AppTypography.titleMedium
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            ..._examples.map((ex) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.writingBlue.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.writingBlue.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex['de'] ?? '',
                          style: AppTypography.titleSmall
                              .copyWith(color: AppColors.writingBlue)),
                      const SizedBox(height: 4),
                      Text(ex['en'] ?? '',
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 32),

          // Start exercises button
          if (_exercises.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    setState(() => _showExercises = true),
                icon: const Icon(Icons.quiz_rounded, size: 18),
                label: Text(
                    'Practice Exercises (${_exercises.length})'),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onComplete,
                child: Text(
                    'Complete Lesson (+${widget.lesson.xpReward} XP)'),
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
    final options =
        (ex['options'] as List?)?.cast<String>() ?? [];
    final correct = ex['answer'];

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_exerciseIndex + 1) / _exercises.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor:
              const AlwaysStoppedAnimation(AppColors.writingBlue),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                    'Exercise ${_exerciseIndex + 1} of ${_exercises.length}',
                    style: AppTypography.labelSmall),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(ex['prompt'] ?? '',
                      style: AppTypography.titleMedium
                          .copyWith(height: 1.5),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: 24),
                ...options.map((o) => Padding(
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
                              width: (_selected == o ||
                                      (_selected != null &&
                                          o == correct))
                                  ? 2
                                  : 1,
                            ),
                            backgroundColor: _selected == o
                                ? (o == correct
                                    ? AppColors.onTertiaryContainer
                                        .withValues(alpha: 0.08)
                                    : AppColors.error
                                        .withValues(alpha: 0.08))
                                : null,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12)),
                          ),
                          child: Text(o),
                        ),
                      ),
                    )),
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
                child: Text(_exerciseIndex < _exercises.length - 1
                    ? 'Next Exercise'
                    : 'See Results'),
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
                  style: AppTypography.headlineSmall
                      .copyWith(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 24),
          Text('Grammar Exercises Complete!',
              style: AppTypography.titleLarge),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child: Text(
                  'Complete Lesson (+${widget.lesson.xpReward} XP)'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRACTICE QUIZ VIEW
// ─────────────────────────────────────────────

class _PracticeView extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onComplete;
  const _PracticeView({required this.lesson, required this.onComplete});

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView> {
  int _qIndex = 0;
  int _score = 0;
  String? _selected;

  List<Map<String, dynamic>> get _questions =>
      (widget.lesson.content['questions'] as List?)
          ?.cast<Map<String, dynamic>>() ??
      [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Practice Quiz',
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
      ),
      body: _qIndex >= _questions.length
          ? _resultView()
          : _questionView(),
    );
  }

  Widget _questionView() {
    final q = _questions[_qIndex];
    final options =
        (q['options'] as List?)?.cast<String>() ?? [];
    final correct = q['answer'];

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_qIndex + 1) / _questions.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor: const AlwaysStoppedAnimation(
              AppColors.listeningPurple),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('${_qIndex + 1} of ${_questions.length}',
                    style: AppTypography.labelSmall),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(q['prompt'] ?? '',
                      style: AppTypography.titleMedium
                          .copyWith(height: 1.5),
                      textAlign: TextAlign.center),
                ),
                const SizedBox(height: 24),
                ...options.map((o) => Padding(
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
                                  : (_selected != null &&
                                          o == correct)
                                      ? AppColors.onTertiaryContainer
                                      : AppColors.outlineVariant,
                              width: _selected == o ? 2 : 1,
                            ),
                            backgroundColor: _selected == o
                                ? (o == correct
                                    ? AppColors.onTertiaryContainer
                                        .withValues(alpha: 0.08)
                                    : AppColors.error
                                        .withValues(alpha: 0.08))
                                : null,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12)),
                          ),
                          child: Text(o),
                        ),
                      ),
                    )),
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
                child: Text(_qIndex < _questions.length - 1
                    ? 'Next'
                    : 'Finish'),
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
              child: Text('$_score/${_questions.length}',
                  style: AppTypography.headlineSmall
                      .copyWith(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 24),
          Text('Practice Complete!', style: AppTypography.titleLarge),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onComplete,
              child: Text(
                  'Complete (+${widget.lesson.xpReward} XP)'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REVIEW VIEW
// ─────────────────────────────────────────────

class _ReviewView extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onComplete;
  const _ReviewView({required this.lesson, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    final content = lesson.content;
    final keyPhrases =
        (content['key_phrases'] as List?)?.cast<String>() ?? [];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Module Review',
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.progressGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.star_rounded,
                      color: Colors.white, size: 28),
                  const SizedBox(height: 12),
                  Text('Module Summary',
                      style: AppTypography.titleLarge
                          .copyWith(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(content['summary'] ?? '',
                style:
                    AppTypography.bodyMedium.copyWith(height: 1.7)),
            const SizedBox(height: 24),
            if (keyPhrases.isNotEmpty) ...[
              Text('Key Phrases',
                  style: AppTypography.titleMedium
                      .copyWith(color: AppColors.primary)),
              const SizedBox(height: 12),
              ...keyPhrases.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.onTertiaryContainer
                          .withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_rounded,
                            color: AppColors.onTertiaryContainer,
                            size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(p,
                                style: AppTypography.bodyMedium)),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onComplete,
                child: Text(
                    'Complete Module (+${lesson.xpReward} XP)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
