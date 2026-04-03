import 'package:equatable/equatable.dart';

/// Task entity for assignments.
class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String type;
  final String description;
  final int xpReward;
  final bool isCompleted;
  final Map<String, dynamic> content;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    this.xpReward = 0,
    this.isCompleted = false,
    this.content = const {},
  });

  factory TaskEntity.fromMap(Map<String, dynamic> map) {
    bool completed = false;
    // Handle join results if mapped as 'user_tasks'
    if (map['user_tasks'] != null) {
      if (map['user_tasks'] is List && (map['user_tasks'] as List).isNotEmpty) {
        completed = (map['user_tasks'] as List).first['is_completed'] ?? false;
      } else if (map['user_tasks'] is Map) {
        completed = map['user_tasks']['is_completed'] ?? false;
      }
    } else {
      completed = map['is_completed'] == true; // Handle direct mapping just in case
    }
    
    return TaskEntity(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      xpReward: map['xp_reward'] ?? 0,
      isCompleted: completed,
      content: map['content'] ?? {},
    );
  }

  @override
  List<Object?> get props =>
      [id, title, type, description, xpReward, isCompleted, content];
}
