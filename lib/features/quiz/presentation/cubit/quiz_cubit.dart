import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/quiz_repository.dart';

// ── States ──

abstract class QuizState extends Equatable {
  const QuizState();
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizInProgress extends QuizState {
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int score;
  final int totalXpEarned;
  final String? selectedAnswer;
  final bool? isCorrect;

  const QuizInProgress({
    required this.questions,
    required this.currentIndex,
    this.score = 0,
    this.totalXpEarned = 0,
    this.selectedAnswer,
    this.isCorrect,
  });

  @override
  List<Object?> get props =>
      [questions, currentIndex, score, totalXpEarned, selectedAnswer, isCorrect];
}

class QuizCompleted extends QuizState {
  final int totalScore;
  final int totalXpEarned;
  final int totalQuestions;

  const QuizCompleted({
    required this.totalScore,
    required this.totalXpEarned,
    required this.totalQuestions,
  });

  @override
  List<Object?> get props => [totalScore, totalXpEarned, totalQuestions];
}

class QuizError extends QuizState {
  final String message;
  const QuizError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Cubit ──

class QuizCubit extends Cubit<QuizState> {
  final QuizRepository _repository;
  QuizCubit(this._repository) : super(QuizInitial());

  Future<void> loadQuiz(String quizType) async {
    emit(QuizLoading());
    try {
      final questions = await _repository.getQuestionsByType(quizType);
      if (questions.isEmpty) {
        emit(const QuizError('No questions available'));
        return;
      }
      emit(QuizInProgress(questions: questions, currentIndex: 0));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> submitAnswer(String answer) async {
    final s = state;
    if (s is! QuizInProgress) return;

    final q = s.questions[s.currentIndex];
    bool correct = false;

    if (q.correctAnswer != null) {
      correct = q.correctAnswer!.toLowerCase() == answer.toLowerCase();
    } else {
      // Speaking/writing — auto-accept for now
      correct = true;
    }

    final xp = correct ? q.xpReward : 0;

    try {
      await _repository.submitAnswer(
        questionId: q.id,
        answer: answer,
        isCorrect: correct,
        xpEarned: xp,
      );
    } catch (_) {}

    emit(QuizInProgress(
      questions: s.questions,
      currentIndex: s.currentIndex,
      score: s.score + (correct ? 1 : 0),
      totalXpEarned: s.totalXpEarned + xp,
      selectedAnswer: answer,
      isCorrect: correct,
    ));
  }

  void nextQuestion() {
    final s = state;
    if (s is! QuizInProgress) return;

    if (s.currentIndex < s.questions.length - 1) {
      emit(QuizInProgress(
        questions: s.questions,
        currentIndex: s.currentIndex + 1,
        score: s.score,
        totalXpEarned: s.totalXpEarned,
      ));
    } else {
      emit(QuizCompleted(
        totalScore: s.score,
        totalXpEarned: s.totalXpEarned,
        totalQuestions: s.questions.length,
      ));
    }
  }
}
