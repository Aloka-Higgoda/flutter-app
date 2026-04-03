import '../entities/task_entity.dart';

/// Abstract tasks repository.
abstract class TasksRepository {
  Future<List<TaskEntity>> getUserTasks();
  Future<void> completeTask(String taskId);
}
