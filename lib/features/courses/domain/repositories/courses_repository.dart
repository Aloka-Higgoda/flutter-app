import '../entities/course.dart';

/// Info about a completed course for the dashboard celebration card.
class CompletedCourseInfo {
  final String courseId;
  final String title;
  final String level;
  final int durationDays;
  final DateTime completedAt;

  const CompletedCourseInfo({
    required this.courseId,
    required this.title,
    required this.level,
    required this.durationDays,
    required this.completedAt,
  });
}

/// Abstract courses repository.
abstract class CoursesRepository {
  Future<List<Course>> getCourses();
  Future<Course> getCourseById(String id);
  Future<void> enrollInCourse(String courseId);
  Future<void> updateModuleProgress(String moduleId, double percent);
  Future<List<CompletedCourseInfo>> getCompletedCourses();
}
