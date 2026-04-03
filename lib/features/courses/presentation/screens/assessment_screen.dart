import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/repositories/lessons_repository.dart';
import '../cubit/courses_cubit.dart';

/// Placement Assessment Quiz — 10 questions, recommends a level.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  bool? _isCorrect;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions =
          await getIt<LessonsRepository>().getAssessmentQuestions();
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _submitAnswer(String answer) {
    if (_selectedAnswer != null) return;
    final correct = _questions[_currentIndex]['correct_answer'];
    setState(() {
      _selectedAnswer = answer;
      _isCorrect = answer == correct;
      if (_isCorrect!) _score++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _isCorrect = null;
      });
    } else {
      context.read<CoursesCubit>().markPlacementCompleted();
      setState(() => _finished = true);
    }
  }

  String get _recommendedLevel {
    if (_score <= 3) return 'A1';
    if (_score <= 5) return 'A2';
    if (_score <= 7) return 'B1';
    return 'B2';
  }

  String get _recommendedCourseId {
    if (_score <= 3) return 'a1';
    if (_score <= 5) return 'a2';
    if (_score <= 7) return 'b1';
    return 'b2';
  }

  String get _levelDescription => switch (_recommendedLevel) {
        'A1' => 'You\'re a complete beginner — and that\'s exciting! Start from the ground up with greetings, numbers, and your first German sentences.',
        'A2' => 'You know the basics! Build on your foundation with shopping, travel, and modal verbs to handle everyday situations.',
        'B1' => 'Impressive! You\'re ready for intermediate topics like media, formal writing, and complex sentence structures.',
        'B2' => 'Ausgezeichnet! You have strong German skills. Challenge yourself with academic language and advanced grammar.',
        _ => '',
      };

  Color get _levelColor => switch (_recommendedLevel) {
        'A1' => AppColors.onTertiaryContainer,
        'A2' => AppColors.writingBlue,
        'B1' => AppColors.readingOrange,
        'B2' => AppColors.listeningPurple,
        _ => AppColors.primary,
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
        title: Text(_finished ? 'Your Result' : 'Placement Assessment',
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
              ? const Center(child: Text('No assessment questions found'))
              : _finished
                  ? _buildResult()
                  : _buildQuiz(),
    );
  }

  Widget _buildQuiz() {
    final q = _questions[_currentIndex];
    final options = (q['options'] as List?)?.cast<String>() ?? [];

    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (_currentIndex + 1) / _questions.length,
          minHeight: 4,
          backgroundColor: AppColors.surfaceContainerHigh,
          valueColor:
              const AlwaysStoppedAnimation(AppColors.primary),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Question ${_currentIndex + 1} of ${_questions.length}',
                  style: AppTypography.labelSmall),
              Text('Score: $_score',
                  style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Question card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(q['prompt'] ?? '',
                          style: AppTypography.titleMedium
                              .copyWith(height: 1.5),
                          textAlign: TextAlign.center),
                      if (q['translation'] != null) ...[
                        const SizedBox(height: 8),
                        Text(q['translation'],
                            style: AppTypography.bodySmall.copyWith(
                                color: AppColors.onSurfaceVariant),
                            textAlign: TextAlign.center),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Options
                ...options.map((o) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _selectedAnswer == null
                              ? () => _submitAnswer(o)
                              : null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                            side: BorderSide(
                              color: _selectedAnswer == o
                                  ? (_isCorrect == true
                                      ? AppColors.onTertiaryContainer
                                      : AppColors.error)
                                  : (_selectedAnswer != null &&
                                          o == _questions[_currentIndex]
                                              ['correct_answer'])
                                      ? AppColors.onTertiaryContainer
                                      : AppColors.outlineVariant,
                              width: _selectedAnswer == o ? 2 : 1,
                            ),
                            backgroundColor: _selectedAnswer == o
                                ? (_isCorrect == true
                                    ? AppColors.onTertiaryContainer
                                        .withValues(alpha: 0.08)
                                    : AppColors.error.withValues(alpha: 0.08))
                                : (_selectedAnswer != null &&
                                        o == _questions[_currentIndex]
                                            ['correct_answer'])
                                    ? AppColors.onTertiaryContainer
                                        .withValues(alpha: 0.08)
                                    : null,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(o),
                        ),
                      ),
                    )),

                if (_selectedAnswer != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _isCorrect == true
                          ? AppColors.onTertiaryContainer
                              .withValues(alpha: 0.08)
                          : AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _isCorrect == true
                          ? 'Richtig! ✓'
                          : 'The correct answer is: ${_questions[_currentIndex]['correct_answer']}',
                      style: AppTypography.bodySmall.copyWith(
                          color: _isCorrect == true
                              ? AppColors.onTertiaryContainer
                              : AppColors.error,
                          fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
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
                onPressed: _selectedAnswer != null ? _nextQuestion : null,
                child: Text(_currentIndex < _questions.length - 1
                    ? 'Next Question'
                    : 'See My Result'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Score circle
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_levelColor, _levelColor.withValues(alpha: 0.6)],
              ),
              boxShadow: [
                BoxShadow(
                  color: _levelColor.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$_score/${_questions.length}',
                      style: AppTypography.headlineMedium
                          .copyWith(color: Colors.white)),
                  Text('correct',
                      style: AppTypography.labelSmall
                          .copyWith(color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Recommendation
          Text('We recommend',
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 8),
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [_levelColor, _levelColor.withValues(alpha: 0.7)],
            ).createShader(bounds),
            child: Text('German $_recommendedLevel',
                style: AppTypography.headlineLarge.copyWith(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _levelColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _levelColor.withValues(alpha: 0.15)),
            ),
            child: Text(_levelDescription,
                style: AppTypography.bodyMedium
                    .copyWith(height: 1.6),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 32),

          // Action buttons
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_levelColor, _levelColor.withValues(alpha: 0.8)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _levelColor.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  context.go('/courses/curriculum/$_recommendedCourseId');
                },
                borderRadius: BorderRadius.circular(14),
                child: Center(
                  child: Text('Start German $_recommendedLevel Course',
                      style: AppTypography.labelLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/courses'),
            child: const Text('Browse all courses instead'),
          ),
        ],
      ),
    );
  }
}
