import 'package:equatable/equatable.dart';

/// Course entity.
class Course extends Equatable {
  final String id;
  final String title;
  final String level;
  final String description;
  final double progress;
  final int totalModules;
  final int completedModules;
  final String duration;
  final bool isEnrolled;
  final List<CourseModule> modules;

  const Course({
    required this.id,
    required this.title,
    required this.level,
    required this.description,
    this.progress = 0.0,
    this.totalModules = 0,
    this.completedModules = 0,
    this.duration = '',
    this.isEnrolled = false,
    this.modules = const [],
  });

  factory Course.fromMap(Map<String, dynamic> map, {List<CourseModule>? modules}) {
    // Handle joined user_courses data
    double progress = 0.0;
    int completedMods = 0;
    bool enrolled = false;

    if (map['user_courses'] is List && (map['user_courses'] as List).isNotEmpty) {
      final uc = (map['user_courses'] as List).first;
      progress = (uc['progress'] as num?)?.toDouble() ?? 0.0;
      completedMods = uc['completed_modules'] ?? 0;
      enrolled = true;
    } else if (map['is_enrolled'] == true) {
      enrolled = true;
      progress = (map['progress'] as num?)?.toDouble() ?? 0.0;
      completedMods = map['completed_modules'] ?? 0;
    } else {
      progress = (map['progress'] as num?)?.toDouble() ?? 0.0;
      completedMods = map['completed_modules'] ?? 0;
    }

    return Course(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      level: map['level'] ?? '',
      description: map['description'] ?? '',
      progress: progress,
      totalModules: map['total_modules'] ?? 0,
      completedModules: completedMods,
      duration: map['duration'] ?? '',
      isEnrolled: enrolled,
      modules: modules ?? const [],
    );
  }

  @override
  List<Object?> get props =>
      [id, title, level, description, progress, totalModules, completedModules, isEnrolled];
}

/// Module within a course.
class CourseModule extends Equatable {
  final String id;
  final String title;
  final String description;
  final int lessonCount;
  final double completionPercent;
  final bool isLocked;

  const CourseModule({
    required this.id,
    required this.title,
    required this.description,
    this.lessonCount = 0,
    this.completionPercent = 0.0,
    this.isLocked = false,
  });

  factory CourseModule.fromMap(Map<String, dynamic> map) {
    double completion = 0.0;
    if (map['user_module_progress'] is List &&
        (map['user_module_progress'] as List).isNotEmpty) {
      completion = ((map['user_module_progress'] as List).first['completion_percent'] as num?)
              ?.toDouble() ?? 0.0;
    } else {
      completion = (map['completion_percent'] as num?)?.toDouble() ?? 0.0;
    }

    return CourseModule(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      lessonCount: map['lesson_count'] ?? 0,
      completionPercent: completion,
      isLocked: map['is_locked'] ?? false,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, description, lessonCount, completionPercent, isLocked];
}
