import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/tasks_repository.dart';

/// Supabase implementation of TasksRepository.
class TasksRepositoryImpl implements TasksRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<TaskEntity>> getUserTasks() async {
    final userId = _client.auth.currentUser?.id;

    // Fetch all available tasks from the pool
    final tasksRes = await _client.from('tasks').select().order('id');
    
    // Fetch completed tasks for this user
    List<Map<String, dynamic>> completedRes = [];
    if (userId != null) {
      completedRes = await _client
          .from('user_tasks')
          .select('task_id, is_completed, completed_at')
          .eq('user_id', userId);
    }

    final completedSet = <String>{};
    for (var row in completedRes) {
      if (row['is_completed'] == true) {
        completedSet.add(row['task_id']);
      }
    }

    // Shuffle all tasks predictably based on the user's ID
    final seed = userId?.hashCode ?? 0;
    final random = Random(seed);
    final List<Map<String, dynamic>> mutableTasks = List<Map<String, dynamic>>.from(tasksRes);
    mutableTasks.shuffle(random);

    final List<TaskEntity> result = [];
    int uncompletedCount = 0;

    for (var map in mutableTasks) {
      final taskId = map['id'] as String;
      final isCompleted = completedSet.contains(taskId);
      
      // If completed, always include in the list to show in completed tab
      // If not completed, we only want to show a limited number (e.g. 3) per day.
      if (isCompleted) {
        map['is_completed'] = true;
        result.add(TaskEntity.fromMap(map));
      } else if (uncompletedCount < 20) {
        map['is_completed'] = false;
        result.add(TaskEntity.fromMap(map));
        uncompletedCount++;
      }
    }

    return result;
  }

  @override
  Future<void> completeTask(String taskId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('user_tasks').upsert({
      'user_id': userId,
      'task_id': taskId,
      'is_completed': true,
      'completed_at': DateTime.now().toIso8601String(),
    });

    // Handle XP and Streak
    final task = await _client
        .from('tasks')
        .select('xp_reward')
        .eq('id', taskId)
        .single();
    final xp = task['xp_reward'] ?? 0;

    final profile = await _client
        .from('profiles')
        .select('total_xp, streak_days, last_task_date')
        .eq('id', userId)
        .single();
    
    int currentStreak = profile['streak_days'] ?? 0;
    final String? lastDateStr = profile['last_task_date'];
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    int newStreak = currentStreak;
    DateTime? lastDate;
    if (lastDateStr != null && lastDateStr.isNotEmpty) {
      try {
        lastDate = DateTime.parse(lastDateStr);
      } catch (_) {}
    }

    if (lastDate == null || lastDate.isBefore(today)) {
       if (lastDate != null && lastDate.add(const Duration(days: 1)) == today) {
         newStreak++;
       } else {
         newStreak = 1;
       }
    }

    await _client.from('profiles').update({
      'total_xp': (profile['total_xp'] ?? 0) + xp,
      'streak_days': newStreak,
      'last_task_date': today.toIso8601String().split('T')[0],
    }).eq('id', userId);
  }
}
