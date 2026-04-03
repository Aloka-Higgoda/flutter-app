import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/course.dart';
import '../../domain/repositories/courses_repository.dart';

/// Supabase implementation of CoursesRepository.
class CoursesRepositoryImpl implements CoursesRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<Course>> getCourses() async {
    final userId = _client.auth.currentUser?.id;

    final coursesRes =
        await _client.from('courses').select().order('level');

    List<Map<String, dynamic>> userCoursesRes = [];
    if (userId != null) {
      userCoursesRes =
          await _client.from('user_courses').select().eq('user_id', userId);
    }

    return (coursesRes as List).map((c) {
      final uc = userCoursesRes.cast<Map<String, dynamic>>().firstWhere(
            (u) => u['course_id'] == c['id'],
            orElse: () => <String, dynamic>{},
          );
      return Course.fromMap({
        ...c,
        if (uc.isNotEmpty) 'is_enrolled': true,
        if (uc.isNotEmpty) 'progress': uc['progress'],
        if (uc.isNotEmpty) 'completed_modules': uc['completed_modules'],
      });
    }).toList();
  }

  @override
  Future<Course> getCourseById(String id) async {
    final userId = _client.auth.currentUser?.id;

    final courseRes =
        await _client.from('courses').select().eq('id', id).single();

    final modulesRes = await _client
        .from('course_modules')
        .select()
        .eq('course_id', id)
        .order('sort_order');

    Map<String, dynamic>? userCourse;
    List<Map<String, dynamic>> modProgress = [];

    if (userId != null) {
      userCourse = await _client
          .from('user_courses')
          .select()
          .eq('user_id', userId)
          .eq('course_id', id)
          .maybeSingle();

      modProgress = await _client
          .from('user_module_progress')
          .select()
          .eq('user_id', userId);
    }

    final isEnrolled = userCourse != null;

    final modules = (modulesRes as List).asMap().entries.map((entry) {
      final i = entry.key;
      final m = entry.value;
      final mp = modProgress.cast<Map<String, dynamic>>().firstWhere(
            (p) => p['module_id'] == m['id'],
            orElse: () => <String, dynamic>{},
          );
      final completion =
          mp.isNotEmpty ? (mp['completion_percent'] as num?)?.toDouble() ?? 0.0 : 0.0;

      // Sequential unlock: module 0 always open, others need previous 100%
      bool locked = m['is_locked'] ?? false;
      if (isEnrolled) {
        if (i == 0) {
          locked = false;
        } else {
          // Check if previous module is complete
          final prevModuleId = (modulesRes as List)[i - 1]['id'];
          final prevMp = modProgress.cast<Map<String, dynamic>>().firstWhere(
                (p) => p['module_id'] == prevModuleId,
                orElse: () => <String, dynamic>{},
              );
          final prevCompletion =
              prevMp.isNotEmpty ? (prevMp['completion_percent'] as num?)?.toDouble() ?? 0.0 : 0.0;
          locked = prevCompletion < 1.0;
        }
      }

      return CourseModule.fromMap({
        ...m,
        'completion_percent': completion,
        'is_locked': locked,
      });
    }).toList();

    return Course.fromMap(
      {
        ...courseRes,
        'is_enrolled': isEnrolled,
        if (userCourse != null) 'progress': userCourse['progress'],
        if (userCourse != null)
          'completed_modules': userCourse['completed_modules'],
      },
      modules: modules,
    );
  }

  @override
  Future<void> enrollInCourse(String courseId) async {
    final userId = _client.auth.currentUser!.id;
    // Deactivate current active course
    await _client
        .from('user_courses')
        .update({'is_active': false})
        .eq('user_id', userId)
        .eq('is_active', true);

    await _client.from('user_courses').upsert({
      'user_id': userId,
      'course_id': courseId,
      'progress': 0.0,
      'completed_modules': 0,
      'is_active': true,
      'enrolled_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> updateModuleProgress(String moduleId, double percent) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('user_module_progress').upsert({
      'user_id': userId,
      'module_id': moduleId,
      'completion_percent': percent,
    });
  }

  @override
  Future<List<CompletedCourseInfo>> getCompletedCourses() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final res = await _client
        .from('user_courses')
        .select('course_id, progress, enrolled_at, completed_at, courses(title, level)')
        .eq('user_id', userId)
        .gte('progress', 1.0);

    return (res as List).map((row) {
      final course = row['courses'] as Map<String, dynamic>;
      final enrolledAt = row['enrolled_at'] != null
          ? DateTime.parse(row['enrolled_at'])
          : DateTime.now();
      final completedAt = row['completed_at'] != null
          ? DateTime.parse(row['completed_at'])
          : DateTime.now();
      final duration = completedAt.difference(enrolledAt).inDays;

      return CompletedCourseInfo(
        courseId: row['course_id'] ?? '',
        title: course['title'] ?? '',
        level: course['level'] ?? '',
        durationDays: duration < 1 ? 1 : duration,
        completedAt: completedAt,
      );
    }).toList();
  }
}
