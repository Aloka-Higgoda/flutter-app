import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/quiz_repository.dart';

/// Supabase implementation of QuizRepository.
class QuizRepositoryImpl implements QuizRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<QuizQuestion>> getQuestionsByType(String type) async {
    List<Map<String, dynamic>> res;
    if (type == 'grammar') {
      res = await _client.from('quiz_questions').select();
    } else {
      res = await _client
          .from('quiz_questions')
          .select()
          .eq('type', type);
    }
    if (res.isEmpty) {
      res = await _client.from('quiz_questions').select();
    }
    return res.map((q) => QuizQuestion.fromMap(q)).toList();
  }

  @override
  Future<List<Activity>> getActivities() async {
    final userId = _client.auth.currentUser?.id;
    List<Map<String, dynamic>> res;

    if (userId != null) {
      res = await _client
          .from('activities')
          .select('*, user_activities!left(completed_tasks)')
          .eq('user_activities.user_id', userId);
    } else {
      res = await _client.from('activities').select();
    }
    return res.map((a) => Activity.fromMap(a)).toList();
  }

  @override
  Future<void> submitAnswer({
    required String questionId,
    required String answer,
    required bool isCorrect,
    required int xpEarned,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('quiz_attempts').insert({
      'user_id': userId,
      'question_id': questionId,
      'selected_answer': answer,
      'is_correct': isCorrect,
      'xp_earned': xpEarned,
    });

    // Update total XP on profile
    if (xpEarned > 0) {
      await _client.rpc('increment_xp', params: {
        'user_id_input': userId,
        'xp_amount': xpEarned,
      }).onError((e, s) async {
        // Fallback if RPC doesn't exist: direct update
        final profile = await _client
            .from('profiles')
            .select('total_xp')
            .eq('id', userId)
            .single();
        await _client.from('profiles').update({
          'total_xp': (profile['total_xp'] ?? 0) + xpEarned,
        }).eq('id', userId);
      });
    }
  }

  @override
  Future<void> updateActivityProgress(
      String activityId, int completedTasks) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    await _client.from('user_activities').upsert({
      'user_id': userId,
      'activity_id': activityId,
      'completed_tasks': completedTasks,
    });
  }
}
