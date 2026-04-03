import 'package:equatable/equatable.dart';

/// Quiz question entity.
class QuizQuestion extends Equatable {
  final String id;
  final String type;
  final String prompt;
  final String? translation;
  final String? imageUrl;
  final String? tip;
  final List<String>? options;
  final String? correctAnswer;
  final int xpReward;

  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.translation,
    this.imageUrl,
    this.tip,
    this.options,
    this.correctAnswer,
    this.xpReward = 10,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    List<String>? opts;
    if (map['options'] is List) {
      opts = (map['options'] as List).cast<String>();
    }
    return QuizQuestion(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      prompt: map['prompt'] ?? '',
      translation: map['translation'],
      imageUrl: map['image_url'],
      tip: map['tip'],
      options: opts,
      correctAnswer: map['correct_answer'],
      xpReward: map['xp_reward'] ?? 10,
    );
  }

  @override
  List<Object?> get props =>
      [id, type, prompt, translation, options, correctAnswer];
}

/// Activity entity for weekly activities.
class Activity extends Equatable {
  final String id;
  final String type;
  final String title;
  final String titleDe;
  final String description;
  final int totalTasks;
  final int completedTasks;
  final int xpReward;

  const Activity({
    required this.id,
    required this.type,
    required this.title,
    required this.titleDe,
    required this.description,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.xpReward = 0,
  });

  factory Activity.fromMap(Map<String, dynamic> map) {
    int completed = 0;
    if (map['user_activities'] is List &&
        (map['user_activities'] as List).isNotEmpty) {
      completed =
          (map['user_activities'] as List).first['completed_tasks'] ?? 0;
    } else {
      completed = map['completed_tasks'] ?? 0;
    }
    return Activity(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      titleDe: map['title_de'] ?? '',
      description: map['description'] ?? '',
      totalTasks: map['total_tasks'] ?? 0,
      completedTasks: completed,
      xpReward: map['xp_reward'] ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      [id, type, title, titleDe, totalTasks, completedTasks];
}
