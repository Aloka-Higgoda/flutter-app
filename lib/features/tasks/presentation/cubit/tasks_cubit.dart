import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

// ── States ──

abstract class TasksState extends Equatable {
  const TasksState();
  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {}

class TasksLoading extends TasksState {}

class TasksLoaded extends TasksState {
  final List<TaskEntity> upcoming;
  final List<TaskEntity> completed;
  final int streakDays;
  final int totalXp;
  final bool showStreakReward;
  
  const TasksLoaded({
    required this.upcoming, 
    required this.completed, 
    this.streakDays = 0, 
    this.totalXp = 0,
    this.showStreakReward = false,
  });
  
  @override
  List<Object?> get props => [upcoming, completed, streakDays, totalXp, showStreakReward];
}

class TasksError extends TasksState {
  final String message;
  const TasksError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Cubit ──

class TasksCubit extends Cubit<TasksState> {
  final TasksRepository _repository;
  final AuthRepository _authRepository;
  TasksCubit(this._repository, this._authRepository) : super(TasksInitial());

  Future<void> loadTasks({bool showStreakReward = false}) async {
    emit(TasksLoading());
    try {
      final tasks = await _repository.getUserTasks();
      final user = await _authRepository.getCurrentUser();
      emit(TasksLoaded(
        upcoming: tasks.where((t) => !t.isCompleted).toList(),
        completed: tasks.where((t) => t.isCompleted).toList(),
        streakDays: user?.streakDays ?? 0,
        totalXp: user?.totalXp ?? 0,
        showStreakReward: showStreakReward,
      ));
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }

  Future<void> completeTask(String taskId) async {
    final prevState = state;
    int oldStreak = 0;
    if (prevState is TasksLoaded) {
      oldStreak = prevState.streakDays;
    }
    
    try {
      await _repository.completeTask(taskId);
      final user = await _authRepository.getCurrentUser();
      final newStreak = user?.streakDays ?? 0;
      
      bool milestoneHit = false;
      if (newStreak > oldStreak && newStreak > 0 && newStreak % 5 == 0) {
        milestoneHit = true;
      }
      
      await loadTasks(showStreakReward: milestoneHit);
    } catch (e) {
      emit(TasksError(e.toString()));
    }
  }
}
