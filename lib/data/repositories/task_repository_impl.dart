import '../../domain/models/task.dart';
import '../../domain/models/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';

/// Implementation of TaskRepository using SQLite
class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _dataSource;

  TaskRepositoryImpl(this._dataSource);

  @override
  Future<String> createTask(Task task) async {
    return await _dataSource.createTask(task);
  }

  @override
  Future<Task?> getTaskById(String id) async {
    return await _dataSource.getTaskById(id);
  }

  @override
  Future<List<Task>> getTasksByMilestoneId(String milestoneId) async {
    return await _dataSource.getTasksByMilestoneId(milestoneId);
  }

  @override
  Future<List<Task>> getTasksByGoalId(String goalId) async {
    return await _dataSource.getTasksByGoalId(goalId);
  }

  @override
  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    return await _dataSource.getTasksByStatus(status);
  }

  @override
  Future<List<Task>> getTasksByScheduledDate(DateTime date) async {
    return await _dataSource.getTasksByScheduledDate(date);
  }

  @override
  Future<List<Task>> getPendingTasks() async {
    return await _dataSource.getPendingTasks();
  }

  @override
  Future<void> updateTask(Task task) async {
    return await _dataSource.updateTask(task);
  }

  @override
  Future<void> deleteTask(String id) async {
    return await _dataSource.deleteTask(id);
  }

  @override
  Future<void> markTaskCompleted(String taskId, DateTime completedAt) async {
    return await _dataSource.markTaskCompleted(taskId, completedAt);
  }

  @override
  Future<void> markTaskMissed(String taskId) async {
    return await _dataSource.markTaskMissed(taskId);
  }
}

