import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/lesson.dart';

/// Supabase implementation for lessons.
class LessonsRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all lessons for a module with user completion status.
  Future<List<Lesson>> getLessonsForModule(String moduleId) async {
    final userId = _client.auth.currentUser?.id;
    List<Map<String, dynamic>> res;

    if (userId != null) {
      res = await _client
          .from('lessons')
          .select('*, user_lessons!left(is_completed)')
          .eq('module_id', moduleId)
          .eq('user_lessons.user_id', userId)
          .order('sort_order', ascending: true);
    } else {
      res = await _client
          .from('lessons')
          .select()
          .eq('module_id', moduleId)
          .order('sort_order', ascending: true);
    }
    return res.map((l) => Lesson.fromMap(l)).toList();
  }

  /// Finds the earliest incomplete lesson for a given course.
  Future<Lesson?> getNextLessonForCourse(String courseId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final modules = await _client
        .from('course_modules')
        .select('id')
        .eq('course_id', courseId)
        .order('sort_order', ascending: true);

    for (var m in modules) {
      final lessons = await getLessonsForModule(m['id']);
      for (var l in lessons) {
        if (!l.isCompleted) {
          return l;
        }
      }
    }
    return null;
  }

  /// Mark a lesson as completed and award XP.
  Future<void> completeLesson(String lessonId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    // Mark lesson complete
    await _client.from('user_lessons').upsert({
      'user_id': userId,
      'lesson_id': lessonId,
      'is_completed': true,
      'completed_at': DateTime.now().toIso8601String(),
    });

    // Get lesson XP and module info
    final lesson = await _client
        .from('lessons')
        .select('xp_reward, module_id')
        .eq('id', lessonId)
        .single();

    // Award XP
    final xp = lesson['xp_reward'] ?? 0;
    if (xp > 0) {
      final profile = await _client
          .from('profiles')
          .select('total_xp')
          .eq('id', userId)
          .single();
      await _client.from('profiles').update({
        'total_xp': (profile['total_xp'] ?? 0) + xp,
      }).eq('id', userId);
    }

    // Update module progress
    final moduleId = lesson['module_id'];
    await _updateModuleProgress(userId, moduleId);
  }

  /// Recalculate module completion %.
  Future<void> _updateModuleProgress(String userId, String moduleId) async {
    // Total lessons in module
    final allLessons = await _client
        .from('lessons')
        .select('id')
        .eq('module_id', moduleId);
    final total = (allLessons as List).length;
    if (total == 0) return;

    // Completed lessons
    final completed = await _client
        .from('user_lessons')
        .select('lesson_id, lessons!inner(module_id)')
        .eq('user_id', userId)
        .eq('is_completed', true)
        .eq('lessons.module_id', moduleId);
    final done = (completed as List).length;

    final percent = done / total;

    await _client.from('user_module_progress').upsert({
      'user_id': userId,
      'module_id': moduleId,
      'completion_percent': percent,
    });

    // Update course progress too
    final module = await _client
        .from('course_modules')
        .select('course_id')
        .eq('id', moduleId)
        .single();
    await _updateCourseProgress(userId, module['course_id']);
  }

  /// Recalculate course completion %.
  Future<void> _updateCourseProgress(String userId, String courseId) async {
    final modules = await _client
        .from('course_modules')
        .select('id')
        .eq('course_id', courseId);
    final totalModules = (modules as List).length;
    if (totalModules == 0) return;

    final modProgress = await _client
        .from('user_module_progress')
        .select('completion_percent')
        .eq('user_id', userId)
        .inFilter('module_id', modules.map((m) => m['id']).toList());

    double totalPercent = 0;
    for (final mp in modProgress) {
      totalPercent += (mp['completion_percent'] as num?)?.toDouble() ?? 0.0;
    }
    final coursePercent = totalPercent / totalModules;
    final completedMods =
        modProgress.where((m) => (m['completion_percent'] ?? 0) >= 1.0).length;

    await _client.from('user_courses').upsert({
      'user_id': userId,
      'course_id': courseId,
      'progress': coursePercent,
      'completed_modules': completedMods,
      'is_active': coursePercent < 1.0,
      if (coursePercent >= 1.0)
        'completed_at': DateTime.now().toIso8601String(),
    });
  }

  /// Get assessment questions.
  Future<List<Map<String, dynamic>>> getAssessmentQuestions() async {
    final res = await _client
        .from('quiz_questions')
        .select()
        .like('id', 'assess_%')
        .order('id');
    return List<Map<String, dynamic>>.from(res);
  }
}
