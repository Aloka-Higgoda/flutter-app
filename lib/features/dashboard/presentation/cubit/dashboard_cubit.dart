import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../courses/domain/entities/course.dart';
import '../../../courses/domain/repositories/courses_repository.dart';

// ── States ──

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final String userName;
  final int streakDays;
  final int totalXp;
  final Course? activeCourse;
  final List<CompletedCourseInfo> completedCourses;
  final Course? nextSuggestedCourse;

  const DashboardLoaded({
    required this.userName,
    required this.streakDays,
    required this.totalXp,
    this.activeCourse,
    this.completedCourses = const [],
    this.nextSuggestedCourse,
  });

  @override
  List<Object?> get props => [
        userName,
        streakDays,
        totalXp,
        activeCourse,
        completedCourses,
        nextSuggestedCourse,
      ];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Level helpers ──

const _levelOrder = ['A1', 'A2', 'B1', 'B2'];

String? _nextLevel(String current) {
  final idx = _levelOrder.indexOf(current);
  if (idx >= 0 && idx < _levelOrder.length - 1) return _levelOrder[idx + 1];
  return null;
}

// ── Cubit ──

class DashboardCubit extends Cubit<DashboardState> {
  final AuthRepository _authRepo;
  final CoursesRepository _coursesRepo;

  DashboardCubit(this._authRepo, this._coursesRepo)
      : super(DashboardInitial());

  /// Full load with loading spinner (used on first load).
  Future<void> loadDashboard() async {
    emit(DashboardLoading());
    await _fetchAndEmit();
  }

  /// Soft refresh without loading spinner (used on tab switch / return).
  Future<void> refreshDashboard() async {
    await _fetchAndEmit();
  }

  Future<void> _fetchAndEmit() async {
    try {
      final user = await _authRepo.getCurrentUser();
      final courses = await _coursesRepo.getCourses();
      final completedCourses = await _coursesRepo.getCompletedCourses();

      // Active course: enrolled and not yet finished
      final active = courses
          .where((c) => c.isEnrolled && c.progress < 1.0)
          .toList();

      // Find the latest completed course level for next suggestion
      Course? nextSuggested;
      if (completedCourses.isNotEmpty) {
        // Sort by completedAt descending to get the latest completion
        final sorted = [...completedCourses]
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
        final latestLevel = sorted.first.level;
        final nextLvl = _nextLevel(latestLevel);
        if (nextLvl != null) {
          // Find the next course that isn't already completed or active
          final completedIds =
              completedCourses.map((c) => c.courseId).toSet();
          nextSuggested = courses.cast<Course?>().firstWhere(
                (c) =>
                    c!.level == nextLvl && !completedIds.contains(c.id),
                orElse: () => null,
              );
        }
      }

      emit(DashboardLoaded(
        userName: user?.name ?? 'Scholar',
        streakDays: user?.streakDays ?? 0,
        totalXp: user?.totalXp ?? 0,
        activeCourse: active.isNotEmpty ? active.first : null,
        completedCourses: completedCourses,
        nextSuggestedCourse: nextSuggested,
      ));
    } catch (e) {
      // On refresh failure, keep existing state if possible
      if (state is DashboardLoaded) return;
      emit(DashboardError(e.toString()));
    }
  }
}
