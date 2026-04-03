import 'package:equatable/equatable.dart';

/// Lesson entity within a course module.
class Lesson extends Equatable {
  final String id;
  final String moduleId;
  final String title;
  final String type; // vocabulary, grammar, practice, review
  final Map<String, dynamic> content;
  final int xpReward;
  final int sortOrder;
  final bool isCompleted;

  const Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.type,
    required this.content,
    this.xpReward = 10,
    this.sortOrder = 0,
    this.isCompleted = false,
  });

  factory Lesson.fromMap(Map<String, dynamic> map) {
    bool completed = false;
    if (map['user_lessons'] is List &&
        (map['user_lessons'] as List).isNotEmpty) {
      completed = (map['user_lessons'] as List).first['is_completed'] ?? false;
    }
    return Lesson(
      id: map['id'] ?? '',
      moduleId: map['module_id'] ?? '',
      title: map['title'] ?? '',
      type: map['type'] ?? '',
      content: map['content'] is Map<String, dynamic>
          ? map['content']
          : <String, dynamic>{},
      xpReward: map['xp_reward'] ?? 10,
      sortOrder: map['sort_order'] ?? 0,
      isCompleted: completed,
    );
  }

  IconLabel get typeLabel => switch (type) {
        'vocabulary' => const IconLabel('📖', 'Vocabulary'),
        'grammar' => const IconLabel('📝', 'Grammar'),
        'practice' => const IconLabel('🎯', 'Practice Quiz'),
        'review' => const IconLabel('✅', 'Module Review'),
        _ => const IconLabel('📄', 'Lesson'),
      };

  @override
  List<Object?> get props => [id, moduleId, title, type, isCompleted];
}

class IconLabel {
  final String emoji;
  final String label;
  const IconLabel(this.emoji, this.label);
}
