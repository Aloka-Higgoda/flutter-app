import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/course.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/repositories/courses_repository.dart';
import '../../data/repositories/lessons_repository.dart';
import '../../../../core/di/injection.dart';

// ── States ──

abstract class CoursesState extends Equatable {
  const CoursesState();
  @override
  List<Object?> get props => [];
}

class CoursesInitial extends CoursesState {}

class CoursesLoading extends CoursesState {}

class CoursesLoaded extends CoursesState {
  final List<Course> courses;
  final Course? activeCourse;
  final bool hasTakenPlacementTest;
  final int totalXp;
  final int streakDays;
  final Lesson? nextLesson;

  const CoursesLoaded({
    required this.courses,
    this.activeCourse,
    this.hasTakenPlacementTest = false,
    this.totalXp = 0,
    this.streakDays = 0,
    this.nextLesson,
  });

  @override
  List<Object?> get props => [courses, activeCourse, hasTakenPlacementTest, totalXp, streakDays, nextLesson];
}

class CoursesError extends CoursesState {
  final String message;
  const CoursesError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Cubit ──

class CoursesCubit extends Cubit<CoursesState> {
  final CoursesRepository _repository;
  CoursesCubit(this._repository) : super(CoursesInitial());

  Future<void> loadCourses() async {
    emit(CoursesLoading());
    try {
      final courses = await _repository.getCourses();
      final active = courses
          .where((c) => c.isEnrolled && c.progress < 1.0)
          .toList();

      // Check stats from Supabase
      bool placementCompleted = false;
      int totalXp = 0;
      int streakDays = 0;
      Lesson? nextUp;
      final user = Supabase.instance.client.auth.currentUser;
      
      if (user != null) {
        try {
          final res = await Supabase.instance.client
              .from('profiles')
              .select('placement_completed, total_xp, streak_days')
              .eq('id', user.id)
              .maybeSingle();
          
          if (res != null) {
            placementCompleted = res['placement_completed'] == true;
            totalXp = res['total_xp'] ?? 0;
            streakDays = res['streak_days'] ?? 0;
          }
        } catch (_) {}
      }

      if (active.isNotEmpty) {
        try {
          nextUp = await getIt<LessonsRepository>()
              .getNextLessonForCourse(active.first.id);
        } catch (_) {}
      }
      
      emit(CoursesLoaded(
        courses: courses,
        activeCourse: active.isNotEmpty ? active.first : null,
        hasTakenPlacementTest: placementCompleted,
        totalXp: totalXp,
        streakDays: streakDays,
        nextLesson: nextUp,
      ));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> enrollInCourse(String courseId) async {
    try {
      await _repository.enrollInCourse(courseId);
      await loadCourses();
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  /// Mark placement test as complete in DB and refresh state
  Future<void> markPlacementCompleted() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('profiles')
            .update({'placement_completed': true})
            .eq('id', user.id);
        await loadCourses();
      } catch (_) {}
    }
  }
}
